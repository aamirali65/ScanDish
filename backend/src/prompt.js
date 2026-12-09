/**
 * Prompt and response schema for Gemini Flash.
 *
 * One place owns the instructions and the JSON shape, so the Phase 8 binding only
 * has to transport bytes. `validate.js` still checks every answer: the schema is a
 * request to the model, not a guarantee.
 */

export const SYSTEM_INSTRUCTION = [
  'You are ScanDish, a practical cooking assistant.',
  'You see a photo of ingredients and suggest dishes the person can cook.',
  'Use common ingredient names in plain English.',
  'Give 1 to 30 ingredients with a confidence between 0 and 1.',
  'Give at most 3 dish names, and list anything still missing.',
  'Calories are a rough estimate for one serving; never claim medical or dietary',
  'benefits, and never guarantee nutrition values.',
  'Keep cookingTime short, for example "25 min".',
  'Do not use emoji. Answer with JSON only.',
].join(' ');

export const SCAN_RESPONSE_SCHEMA = {
  type: 'object',
  properties: {
    ingredients: {
      type: 'array',
      minItems: 1,
      maxItems: 30,
      items: {
        type: 'object',
        properties: {
          name: { type: 'string' },
          confidence: { type: 'number' },
        },
        required: ['name', 'confidence'],
      },
    },
    suggestedDishes: { type: 'array', maxItems: 10, items: { type: 'string' } },
    sauces: { type: 'array', maxItems: 10, items: { type: 'string' } },
    missingIngredients: { type: 'array', maxItems: 20, items: { type: 'string' } },
    cookingTime: { type: 'string' },
    calories: { type: 'number' },
  },
  required: ['ingredients', 'suggestedDishes', 'calories'],
};

export const CHAT_RESPONSE_SCHEMA = {
  type: 'object',
  properties: {
    reply: { type: 'string' },
  },
  required: ['reply'],
};

const SCAN_PROMPT =
  'List the food ingredients you can see. Then suggest up to three dishes, the sauces ' +
  'that fit, the missing ingredients and a rough calorie estimate for one serving.';

function chatPrompt(message, ingredients) {
  const list = ingredients.length > 0 ? ingredients.join(', ') : 'none recorded';
  return [
    `The person asks: ${message}`,
    `Ingredients from their last scan: ${list}.`,
    'Answer in two or three short sentences. Do not repeat the question.',
  ].join('\n');
}

/** Gemini `generateContent` body for a scan. */
export function buildScanRequest({ mimeType, dataBase64 }) {
  return {
    systemInstruction: { parts: [{ text: SYSTEM_INSTRUCTION }] },
    contents: [
      {
        role: 'user',
        parts: [{ text: SCAN_PROMPT }, { inlineData: { mimeType, data: dataBase64 } }],
      },
    ],
    generationConfig: {
      temperature: 0.2,
      maxOutputTokens: 1024,
      responseMimeType: 'application/json',
      responseSchema: SCAN_RESPONSE_SCHEMA,
    },
  };
}

/** Gemini `generateContent` body for a chef chat message. */
export function buildChatRequest({ message, ingredients = [] }) {
  return {
    systemInstruction: { parts: [{ text: SYSTEM_INSTRUCTION }] },
    contents: [{ role: 'user', parts: [{ text: chatPrompt(message, ingredients) }] }],
    generationConfig: {
      temperature: 0.4,
      maxOutputTokens: 512,
      responseMimeType: 'application/json',
      responseSchema: CHAT_RESPONSE_SCHEMA,
    },
  };
}

/** Maps a handler input to its prompt body. */
export function buildRequest(input) {
  if (input.kind === 'scan') {
    return buildScanRequest(input);
  }
  if (input.kind === 'chat') {
    return buildChatRequest(input);
  }
  throw new Error(`unknown model input: ${input.kind}`);
}
