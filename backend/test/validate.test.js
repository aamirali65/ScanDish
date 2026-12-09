import test from 'node:test';
import assert from 'node:assert/strict';

import { AppError } from '../src/errors.js';
import {
  LIMITS,
  readDeviceId,
  readJsonBody,
  sniffImageMime,
  validateChatOutput,
  validateChatPayload,
  validateScanOutput,
  validateScanPayload,
} from '../src/validate.js';

const JPEG_BYTES = new Uint8Array([0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46, 0x49, 0x46, 0x00, 0x01]);
const PNG_BYTES = new Uint8Array([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d]);
const WEBP_BYTES = new Uint8Array([
  0x52, 0x49, 0x46, 0x46, 0x24, 0x00, 0x00, 0x00, 0x57, 0x45, 0x42, 0x50, 0x56, 0x50, 0x38, 0x20,
]);

const base64 = (bytes) => Buffer.from(bytes).toString('base64');

function jsonRequest(url, body, headers = {}) {
  return new Request(url, {
    method: 'POST',
    headers: { 'content-type': 'application/json', ...headers },
    body: typeof body === 'string' ? body : JSON.stringify(body),
  });
}

test('device id must be present and well formed', () => {
  const ok = new Request('https://x.test/', { headers: { 'x-device-id': 'abc-12345678' } });
  assert.equal(readDeviceId(ok), 'abc-12345678');

  for (const bad of ['', 'short', 'has space 123', 'x'.repeat(65)]) {
    const request = new Request('https://x.test/', { headers: { 'x-device-id': bad } });
    assert.throws(() => readDeviceId(request), (error) => error instanceof AppError && error.code === 'INVALID_DEVICE');
  }
});

test('body must be JSON and not empty', async () => {
  const textPlain = new Request('https://x.test/', {
    method: 'POST',
    headers: { 'content-type': 'text/plain' },
    body: '{}',
  });
  await assert.rejects(readJsonBody(textPlain), (error) => error.code === 'UNSUPPORTED_MEDIA_TYPE');

  await assert.rejects(
    readJsonBody(jsonRequest('https://x.test/', '')),
    (error) => error.code === 'INVALID_JSON',
  );
  await assert.rejects(
    readJsonBody(jsonRequest('https://x.test/', '{not json')),
    (error) => error.code === 'INVALID_JSON',
  );
  await assert.rejects(
    readJsonBody(jsonRequest('https://x.test/', '[]')),
    (error) => error.code === 'INVALID_JSON',
  );

  await assert.rejects(
    readJsonBody(jsonRequest('https://x.test/', { a: 1 }, { 'content-length': String(LIMITS.maxBodyBytes + 1) })),
    (error) => error.code === 'PAYLOAD_TOO_LARGE',
  );

  const parsed = await readJsonBody(jsonRequest('https://x.test/', { image: {} }));
  assert.deepEqual(parsed, { image: {} });
});

test('image bytes decide the real type', () => {
  assert.equal(sniffImageMime(JPEG_BYTES), 'image/jpeg');
  assert.equal(sniffImageMime(PNG_BYTES), 'image/png');
  assert.equal(sniffImageMime(WEBP_BYTES), 'image/webp');
  assert.equal(sniffImageMime(new Uint8Array([1, 2, 3, 4])), null);
});

test('scan payload accepts a matching jpeg', () => {
  const parsed = validateScanPayload({ image: { mimeType: 'image/jpeg', data: base64(JPEG_BYTES) } });
  assert.equal(parsed.mimeType, 'image/jpeg');
  assert.equal(parsed.bytes.length, JPEG_BYTES.length);
});

test('scan payload rejects bad mime, bad base64 and mismatched bytes', () => {
  const cases = [
    {},
    { image: null },
    { image: { mimeType: 'image/gif', data: base64(JPEG_BYTES) } },
    { image: { mimeType: 'image/jpeg', data: '***not base64***' } },
    { image: { mimeType: 'image/png', data: base64(JPEG_BYTES) } },
    { image: { mimeType: 'image/jpeg', data: base64(new Uint8Array([9, 9, 9, 9])) } },
    { image: { mimeType: 'image/jpeg', data: base64(JPEG_BYTES) }, ingredientsHint: ['x'.repeat(61)] },
  ];
  for (const body of cases) {
    assert.throws(() => validateScanPayload(body), (error) => error instanceof AppError && error.code === 'INVALID_PAYLOAD');
  }
});

test('chat payload trims the message and checks the length', () => {
  assert.deepEqual(validateChatPayload({ message: '  What can I cook?  ' }), {
    message: 'What can I cook?',
    ingredients: [],
  });
  assert.deepEqual(validateChatPayload({ message: 'Hi', ingredients: [' Tomato '] }), {
    message: 'Hi',
    ingredients: ['Tomato'],
  });
  assert.throws(() => validateChatPayload({ message: '   ' }), (error) => error.code === 'INVALID_PAYLOAD');
  assert.throws(
    () => validateChatPayload({ message: 'x'.repeat(LIMITS.maxMessageLength + 1) }),
    (error) => error.code === 'INVALID_PAYLOAD',
  );
  assert.throws(
    () => validateChatPayload({ message: 'Hi', ingredients: Array(LIMITS.maxIngredients + 1).fill('a') }),
    (error) => error.code === 'INVALID_PAYLOAD',
  );
});

test('scan output is normalised when valid', () => {
  const result = validateScanOutput({
    ingredients: [{ name: ' Tomato ', confidence: 0.91 }],
    suggestedDishes: ['Pasta'],
    calories: 410.6,
    cookingTime: '20 min',
  });
  assert.equal(result.ingredients[0].name, 'Tomato');
  assert.equal(result.calories, 411);
  assert.deepEqual(result.sauces, []);
  assert.deepEqual(result.missingIngredients, []);
});

test('scan output rejects every unusable shape', () => {
  const bad = [
    null,
    {},
    { ingredients: [] },
    { ingredients: [{ name: '', confidence: 0.5 }] },
    { ingredients: [{ name: 'Tomato' }] },
    { ingredients: [{ name: 'Tomato', confidence: 2 }] },
    { ingredients: [{ name: 'Tomato', confidence: 0.5 }], calories: -1 },
    { ingredients: [{ name: 'Tomato', confidence: 0.5 }], calories: 10, sauces: 'pesto' },
    { ingredients: [{ name: 'Tomato', confidence: 0.5 }], calories: 10, suggestedDishes: [1] },
  ];
  for (const raw of bad) {
    assert.throws(() => validateScanOutput(raw), (error) => error.code === 'AI_INVALID_OUTPUT');
  }
});

test('chat output must be a non-empty reply', () => {
  assert.deepEqual(validateChatOutput({ reply: ' Add salt. ' }), { reply: 'Add salt.' });
  assert.throws(() => validateChatOutput({}), (error) => error.code === 'AI_INVALID_OUTPUT');
  assert.throws(
    () => validateChatOutput({ reply: 'x'.repeat(LIMITS.maxReplyLength + 1) }),
    (error) => error.code === 'AI_INVALID_OUTPUT',
  );
});
