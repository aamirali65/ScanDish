import test from 'node:test';
import assert from 'node:assert/strict';

import { createHandler } from '../src/handlers.js';

const JPEG_BYTES = new Uint8Array([0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46, 0x49, 0x46, 0x00, 0x01]);
const IMAGE_BASE64 = Buffer.from(JPEG_BYTES).toString('base64');

function memoryKv(initial = {}) {
  const store = new Map(Object.entries(initial));
  return {
    store,
    async get(key) {
      return store.has(key) ? store.get(key) : null;
    },
    async put(key, value) {
      store.set(key, value);
    },
  };
}

function scanResult(overrides = {}) {
  return {
    ingredients: [
      { name: 'Roma Tomato', confidence: 0.96 },
      { name: 'Fresh Basil', confidence: 0.9 },
    ],
    suggestedDishes: ['Tuscan Creamy Chicken'],
    sauces: ['Pesto'],
    missingIngredients: ['Chicken'],
    cookingTime: '30 min',
    calories: 450,
    ...overrides,
  };
}

function makeHandler({ gemini, kv = memoryKv(), dailyLimit = 5, now } = {}) {
  const calls = [];
  const model = gemini === undefined
    ? { generate: async (input) => { calls.push(input); return input.kind === 'chat' ? { reply: 'Add salt.' } : scanResult(); } }
    : gemini;
  const handler = createHandler({ kv, gemini: model, dailyLimit, now });
  return { handler, calls, kv };
}

function scanRequest(body = { image: { mimeType: 'image/jpeg', data: IMAGE_BASE64 } }, headers = {}) {
  return new Request('https://api.test/v1/scan', {
    method: 'POST',
    headers: { 'content-type': 'application/json', 'x-device-id': 'device-12345678', ...headers },
    body: JSON.stringify(body),
  });
}

function chatRequest(body = { message: 'What can I cook?' }) {
  return new Request('https://api.test/v1/chat', {
    method: 'POST',
    headers: { 'content-type': 'application/json', 'x-device-id': 'device-12345678' },
    body: JSON.stringify(body),
  });
}

async function json(response) {
  return JSON.parse(await response.text());
}

test('health answers without a model or a scan', async () => {
  const { handler } = makeHandler({ gemini: null });
  const response = await handler(new Request('https://api.test/health'));
  const body = await json(response);

  assert.equal(response.status, 200);
  assert.equal(body.ok, true);
  assert.equal(body.aiConfigured, false);
});

test('unknown paths and wrong methods are rejected', async () => {
  const { handler } = makeHandler();

  const missing = await handler(new Request('https://api.test/v9/nope'));
  assert.equal(missing.status, 404);
  assert.equal((await json(missing)).error.code, 'NOT_FOUND');

  const wrongMethod = await handler(new Request('https://api.test/v1/scan'));
  assert.equal(wrongMethod.status, 405);
  assert.equal((await json(wrongMethod)).error.code, 'METHOD_NOT_ALLOWED');
});

test('a valid scan returns the result and the remaining quota', async () => {
  const { handler, calls } = makeHandler();
  const response = await handler(scanRequest());
  const body = await json(response);

  assert.equal(response.status, 200);
  assert.equal(body.result.ingredients.length, 2);
  assert.equal(body.quota.limit, 5);
  assert.equal(body.quota.remaining, 4);
  assert.match(body.quota.resetsAt, /T00:00:00\.000Z$/);
  assert.equal(calls[0].kind, 'scan');
  assert.equal(calls[0].mimeType, 'image/jpeg');
});

test('validation failures do not use the quota', async () => {
  const kv = memoryKv();
  const { handler } = makeHandler({ kv });

  const noDevice = await handler(
    new Request('https://api.test/v1/scan', {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: '{}',
    }),
  );
  assert.equal(noDevice.status, 401);
  assert.equal((await json(noDevice)).error.code, 'INVALID_DEVICE');

  const badImage = await handler(
    scanRequest({ image: { mimeType: 'image/png', data: IMAGE_BASE64 } }),
  );
  assert.equal(badImage.status, 400);
  assert.equal((await json(badImage)).error.code, 'INVALID_PAYLOAD');

  assert.equal(kv.store.size, 0);
});

test('the daily quota blocks the next scan and returns 429', async () => {
  const { handler, calls } = makeHandler({ dailyLimit: 2 });

  assert.equal((await handler(scanRequest())).status, 200);
  assert.equal((await handler(scanRequest())).status, 200);

  const blocked = await handler(scanRequest());
  const body = await json(blocked);

  assert.equal(blocked.status, 429);
  assert.equal(body.error.code, 'QUOTA_EXCEEDED');
  assert.equal(calls.length, 2, 'the model is not called after the limit');
});

test('a model failure is refunded and answers 503', async () => {
  let attempts = 0;
  const kv = memoryKv();
  const { handler } = makeHandler({
    kv,
    gemini: {
      generate: async () => {
        attempts += 1;
        throw new Error('upstream timeout');
      },
    },
  });

  const failed = await handler(scanRequest());
  assert.equal(failed.status, 503);
  assert.equal((await json(failed)).error.code, 'AI_UNAVAILABLE');
  assert.equal(attempts, 1);

  const key = [...kv.store.keys()][0];
  assert.equal(kv.store.get(key), '0', 'quota is refunded after a failed call');
});

test('invalid model output is rejected with 502', async () => {
  const { handler } = makeHandler({
    gemini: { generate: async () => ({ ingredients: [{ name: 'Tomato', confidence: 5 }] }) },
  });

  const response = await handler(scanRequest());
  assert.equal(response.status, 502);
  assert.equal((await json(response)).error.code, 'AI_INVALID_OUTPUT');
});

test('without a model binding the scan says AI is not configured', async () => {
  const { handler } = makeHandler({ gemini: null });

  const response = await handler(scanRequest());
  assert.equal(response.status, 503);
  assert.equal((await json(response)).error.code, 'AI_UNAVAILABLE');
});

test('chat passes the ingredients to the model and returns the reply', async () => {
  const { handler, calls } = makeHandler();

  const response = await handler(
    chatRequest({ message: 'What can I cook?', ingredients: ['Roma Tomato', 'Basil'] }),
  );
  const body = await json(response);

  assert.equal(response.status, 200);
  assert.equal(body.reply, 'Add salt.');
  assert.equal(body.quota.limit, 5);
  assert.equal(body.quota.remaining, 4);
  assert.deepEqual(calls[0], {
    kind: 'chat',
    message: 'What can I cook?',
    ingredients: ['Roma Tomato', 'Basil'],
  });
});
