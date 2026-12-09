import { AppError } from './errors.js';

/** Explicit limits. The client enforces the same numbers where it can. */
export const LIMITS = {
  maxBodyBytes: 6 * 1024 * 1024,
  maxImageBytes: 4 * 1024 * 1024,
  maxIngredients: 30,
  maxIngredientName: 60,
  maxMessageLength: 1000,
  maxReplyLength: 4000,
  maxDishes: 10,
  maxSauces: 10,
  maxMissing: 20,
  maxCalories: 5000,
};

const ALLOWED_MIME = new Set(['image/jpeg', 'image/png', 'image/webp']);
const BASE64 = /^[A-Za-z0-9+/]+={0,2}$/;

export function byteLength(text) {
  return new TextEncoder().encode(text).length;
}

export function readDeviceId(request) {
  const value = (request.headers.get('x-device-id') || '').trim();
  if (!/^[A-Za-z0-9-]{8,64}$/.test(value)) {
    throw new AppError(
      'INVALID_DEVICE',
      'Send a stable device id in the x-device-id header (8 to 64 letters, digits or dashes).',
      401,
    );
  }
  return value;
}

export async function readJsonBody(request) {
  const contentType = (request.headers.get('content-type') || '').split(';')[0].trim().toLowerCase();
  if (contentType !== 'application/json') {
    throw new AppError('UNSUPPORTED_MEDIA_TYPE', 'Send the body as application/json.', 415);
  }
  const declared = Number(request.headers.get('content-length') || 0);
  if (Number.isFinite(declared) && declared > LIMITS.maxBodyBytes) {
    throw new AppError('PAYLOAD_TOO_LARGE', 'The request body is too large.', 413);
  }
  const text = await request.text();
  if (byteLength(text) > LIMITS.maxBodyBytes) {
    throw new AppError('PAYLOAD_TOO_LARGE', 'The request body is too large.', 413);
  }
  if (!text.trim()) {
    throw new AppError('INVALID_JSON', 'The request body is empty.');
  }
  let parsed;
  try {
    parsed = JSON.parse(text);
  } catch {
    throw new AppError('INVALID_JSON', 'The request body is not valid JSON.');
  }
  if (parsed === null || typeof parsed !== 'object' || Array.isArray(parsed)) {
    throw new AppError('INVALID_JSON', 'The request body must be a JSON object.');
  }
  return parsed;
}

/** Detects the real image type from its first bytes. */
export function sniffImageMime(bytes) {
  if (bytes.length >= 3 && bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff) {
    return 'image/jpeg';
  }
  if (
    bytes.length >= 8 &&
    bytes[0] === 0x89 &&
    bytes[1] === 0x50 &&
    bytes[2] === 0x4e &&
    bytes[3] === 0x47
  ) {
    return 'image/png';
  }
  if (
    bytes.length >= 12 &&
    bytes[0] === 0x52 &&
    bytes[1] === 0x49 &&
    bytes[2] === 0x46 &&
    bytes[3] === 0x46 &&
    bytes[8] === 0x57 &&
    bytes[9] === 0x45 &&
    bytes[10] === 0x42 &&
    bytes[11] === 0x50
  ) {
    return 'image/webp';
  }
  return null;
}

function decodeBase64(value) {
  if (typeof value !== 'string' || value.length < 8 || !BASE64.test(value)) {
    throw new AppError('INVALID_PAYLOAD', 'image.data must be base64 text.');
  }
  let bytes;
  try {
    const binary = atob(value);
    bytes = Uint8Array.from(binary, (char) => char.charCodeAt(0));
  } catch {
    throw new AppError('INVALID_PAYLOAD', 'image.data is not valid base64.');
  }
  if (bytes.length === 0) {
    throw new AppError('INVALID_PAYLOAD', 'image.data is empty.');
  }
  if (bytes.length > LIMITS.maxImageBytes) {
    throw new AppError('PAYLOAD_TOO_LARGE', 'The image is larger than 4 MB.', 413);
  }
  return bytes;
}

export function validateScanPayload(body) {
  const image = body.image;
  if (!image || typeof image !== 'object' || Array.isArray(image)) {
    throw new AppError('INVALID_PAYLOAD', 'Send an image object with mimeType and data.');
  }
  const mimeType = typeof image.mimeType === 'string' ? image.mimeType.toLowerCase() : '';
  if (!ALLOWED_MIME.has(mimeType)) {
    throw new AppError('INVALID_PAYLOAD', 'image.mimeType must be image/jpeg, image/png or image/webp.');
  }
  const bytes = decodeBase64(image.data);
  const detected = sniffImageMime(bytes);
  if (detected === null) {
    throw new AppError('INVALID_PAYLOAD', 'image.data does not look like a supported image.');
  }
  if (detected !== mimeType) {
    throw new AppError('INVALID_PAYLOAD', 'image.mimeType does not match the image bytes.');
  }
  if (body.ingredientsHint !== undefined && !isStringList(body.ingredientsHint, LIMITS.maxIngredients)) {
    throw new AppError('INVALID_PAYLOAD', 'ingredientsHint must be a short list of names.');
  }
  return { mimeType, dataBase64: image.data, bytes };
}

export function validateChatPayload(body) {
  const message = typeof body.message === 'string' ? body.message.trim() : '';
  if (!message) {
    throw new AppError('INVALID_PAYLOAD', 'Send a non-empty message.');
  }
  if (message.length > LIMITS.maxMessageLength) {
    throw new AppError('INVALID_PAYLOAD', 'The message is too long.');
  }
  let ingredients = [];
  if (body.ingredients !== undefined) {
    if (!isStringList(body.ingredients, LIMITS.maxIngredients)) {
      throw new AppError('INVALID_PAYLOAD', 'ingredients must be a short list of names.');
    }
    ingredients = body.ingredients.map((item) => item.trim());
  }
  return { message, ingredients };
}

export function isStringList(value, max) {
  return (
    Array.isArray(value) &&
    value.length <= max &&
    value.every(
      (item) => typeof item === 'string' && item.trim().length > 0 && item.length <= LIMITS.maxIngredientName,
    )
  );
}

/**
 * The model output is untrusted. Reject the whole answer when its shape is wrong
 * instead of rendering a partial or empty result.
 */
export function validateScanOutput(raw) {
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) {
    throw new AppError('AI_INVALID_OUTPUT', 'The model returned an unexpected answer.', 502);
  }
  if (!Array.isArray(raw.ingredients) || raw.ingredients.length === 0) {
    throw new AppError('AI_INVALID_OUTPUT', 'The model returned no ingredients.', 502);
  }
  if (raw.ingredients.length > LIMITS.maxIngredients) {
    throw new AppError('AI_INVALID_OUTPUT', 'The model returned too many ingredients.', 502);
  }
  const ingredients = raw.ingredients.map((item) => {
    if (!item || typeof item !== 'object') {
      throw new AppError('AI_INVALID_OUTPUT', 'The model returned a malformed ingredient.', 502);
    }
    const name = typeof item.name === 'string' ? item.name.trim() : '';
    if (!name || name.length > LIMITS.maxIngredientName) {
      throw new AppError('AI_INVALID_OUTPUT', 'The model returned an invalid ingredient name.', 502);
    }
    const confidence = Number(item.confidence);
    if (!Number.isFinite(confidence) || confidence < 0 || confidence > 1) {
      throw new AppError('AI_INVALID_OUTPUT', 'The model returned an invalid confidence.', 502);
    }
    return { name, confidence };
  });

  const dishes = optionalStringList(raw.suggestedDishes, LIMITS.maxDishes, 'suggestedDishes');
  const sauces = optionalStringList(raw.sauces, LIMITS.maxSauces, 'sauces');
  const missing = optionalStringList(raw.missingIngredients, LIMITS.maxMissing, 'missingIngredients');

  const calories = Number(raw.calories);
  if (!Number.isFinite(calories) || calories < 0 || calories > LIMITS.maxCalories) {
    throw new AppError('AI_INVALID_OUTPUT', 'The model returned an invalid calorie estimate.', 502);
  }
  const cookingTime = typeof raw.cookingTime === 'string' ? raw.cookingTime.trim().slice(0, 40) : '';

  return {
    ingredients,
    suggestedDishes: dishes,
    sauces,
    missingIngredients: missing,
    cookingTime,
    calories: Math.round(calories),
  };
}

function optionalStringList(value, max, field) {
  if (value === undefined) return [];
  if (!Array.isArray(value) || value.length > max) {
    throw new AppError('AI_INVALID_OUTPUT', `The model returned an invalid ${field} list.`, 502);
  }
  return value.map((item) => {
    if (typeof item !== 'string' || !item.trim() || item.length > 120) {
      throw new AppError('AI_INVALID_OUTPUT', `The model returned an invalid ${field} item.`, 502);
    }
    return item.trim();
  });
}

export function validateChatOutput(raw) {
  const reply = raw && typeof raw === 'object' && typeof raw.reply === 'string' ? raw.reply.trim() : '';
  if (!reply || reply.length > LIMITS.maxReplyLength) {
    throw new AppError('AI_INVALID_OUTPUT', 'The model returned an invalid reply.', 502);
  }
  return { reply };
}
