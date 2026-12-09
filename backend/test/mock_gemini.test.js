import test from 'node:test';
import assert from 'node:assert/strict';

import { createMockGemini } from '../src/mock_gemini.js';
import { createHandler } from '../src/handlers.js';
import { validateChatOutput, validateScanOutput } from '../src/validate.js';

const mock = createMockGemini();

test('the mock scan answers pass the Worker output validation', async () => {
  const raw = await mock.generate({
    kind: 'scan',
    mimeType: 'image/jpeg',
    dataBase64: 'AAAA',
  });
  const result = validateScanOutput(raw);

  assert.equal(result.ingredients.length, 3);
  assert.equal(result.ingredients[0].name, 'Roma Tomato');
  assert.equal(result.calories, 450);
  assert.deepEqual(result.suggestedDishes[0], 'Tuscan Creamy Chicken');
});

test('the mock chat answer names the ingredients and passes validation', async () => {
  const raw = await mock.generate({
    kind: 'chat',
    message: 'What can I cook?',
    ingredients: ['Roma Tomato', 'Fresh Basil'],
  });
  const reply = validateChatOutput(raw);

  assert.match(reply.reply, /Roma Tomato, Fresh Basil/);
  assert.match(reply.reply, /estimate/);
});

test('the mock chat answer is safe without ingredients', async () => {
  const raw = await mock.generate({ kind: 'chat', message: 'What can I cook?' });
  assert.match(validateChatOutput(raw).reply, /what you have at home/);
});

test('the mock is deterministic', async () => {
  const input = { kind: 'chat', message: 'Hi', ingredients: ['Onion'] };
  assert.deepEqual(await mock.generate(input), await mock.generate(input));
});

test('the mock rejects an unknown input kind', async () => {
  await assert.rejects(mock.generate({ kind: 'nope' }), /unknown input/);
});

test('with the mock as the model the handler answers 200 and spends quota', async () => {
  const store = new Map();
  const handler = createHandler({
    kv: {
      get: async (key) => (store.has(key) ? store.get(key) : null),
      put: async (key, value) => store.set(key, value),
    },
    gemini: createMockGemini(),
    dailyLimit: 2,
    aiMode: 'mock',
  });

  const request = new Request('https://api.test/v1/scan', {
    method: 'POST',
    headers: { 'content-type': 'application/json', 'x-device-id': 'device-12345678' },
    body: JSON.stringify({
      image: {
        mimeType: 'image/jpeg',
        data: Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0, 0x10, 0x4a, 0x46, 0x49, 0x46, 0, 1]).toString('base64'),
      },
    }),
  });

  const first = await handler(request);
  const body = JSON.parse(await first.text());
  assert.equal(first.status, 200);
  assert.equal(body.result.ingredients.length, 3);
  assert.equal(body.quota.limit, 2);
  assert.equal(body.quota.remaining, 1);

  const health = JSON.parse(await (await handler(new Request('https://api.test/health'))).text());
  assert.equal(health.aiConfigured, true);
  assert.equal(health.aiMode, 'mock');
});
