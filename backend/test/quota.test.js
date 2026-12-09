import test from 'node:test';
import assert from 'node:assert/strict';

import { createHandler } from '../src/handlers.js';

const JPEG_BYTES = new Uint8Array([0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46, 0x49, 0x46, 0x00, 0x01]);
const IMAGE_BASE64 = Buffer.from(JPEG_BYTES).toString('base64');

function recordingKv(initial = {}) {
  const store = new Map(Object.entries(initial));
  const puts = [];
  return {
    store,
    puts,
    async get(key) {
      return store.has(key) ? store.get(key) : null;
    },
    async put(key, value, options) {
      puts.push({ key, value, options });
      store.set(key, value);
    },
  };
}

function scanResult() {
  return {
    ingredients: [{ name: 'Roma Tomato', confidence: 0.9 }],
    suggestedDishes: ['Pasta'],
    calories: 400,
  };
}

function handlerWith({ kv, now, dailyLimit = 5, generate } = {}) {
  return createHandler({
    kv,
    gemini: {
      generate:
        generate ??
        (async (input) => (input.kind === 'chat' ? { reply: 'Add salt.' } : scanResult())),
    },
    dailyLimit,
    now,
  });
}

function scanRequest(device = 'device-aaaa1111') {
  return new Request('https://api.test/v1/scan', {
    method: 'POST',
    headers: { 'content-type': 'application/json', 'x-device-id': device },
    body: JSON.stringify({ image: { mimeType: 'image/jpeg', data: IMAGE_BASE64 } }),
  });
}

function chatRequest(device = 'device-aaaa1111') {
  return new Request('https://api.test/v1/chat', {
    method: 'POST',
    headers: { 'content-type': 'application/json', 'x-device-id': device },
    body: JSON.stringify({ message: 'What can I cook?' }),
  });
}

test('the quota resets at UTC midnight without a cleanup job', async () => {
  let time = new Date('2026-12-09T22:00:00.000Z');
  const now = () => new Date(time);
  const kv = recordingKv();
  const handler = handlerWith({ kv, now, dailyLimit: 1 });

  const first = await handler(scanRequest());
  assert.equal(first.status, 200);
  const body = await first.json();
  assert.equal(body.quota.remaining, 0);
  assert.equal(body.quota.resetsAt, '2026-12-10T00:00:00.000Z');

  const sameDay = await handler(scanRequest());
  assert.equal(sameDay.status, 429);

  time = new Date('2026-12-10T00:00:01.000Z');
  const nextDay = await handler(scanRequest());
  assert.equal(nextDay.status, 200);
  assert.equal([...kv.store.keys()].length, 2, 'one key per UTC day');
});

test('each device has its own daily budget', async () => {
  const kv = recordingKv();
  const handler = handlerWith({ kv, dailyLimit: 1 });

  assert.equal((await handler(scanRequest('device-aaaa1111'))).status, 200);
  assert.equal((await handler(scanRequest('device-aaaa1111'))).status, 429);
  assert.equal((await handler(scanRequest('device-bbbb2222'))).status, 200);
  assert.equal((await handler(chatRequest('device-cccc3333'))).status, 200);
});

test('a 429 tells the client when to retry', async () => {
  let time = new Date('2026-12-09T06:00:00.000Z');
  const now = () => new Date(time);
  const handler = handlerWith({ kv: recordingKv(), now, dailyLimit: 1 });

  await handler(scanRequest());
  const blocked = await handler(scanRequest());
  const body = await blocked.json();

  assert.equal(blocked.status, 429);
  assert.equal(body.error.code, 'QUOTA_EXCEEDED');
  // 18 hours until midnight UTC.
  assert.equal(blocked.headers.get('retry-after'), String(18 * 60 * 60));
});

test('quota keys expire after two days', async () => {
  const kv = recordingKv();
  const handler = handlerWith({ kv, dailyLimit: 5 });

  await handler(scanRequest());
  assert.equal(kv.puts[0].options.expirationTtl, 60 * 60 * 48);

  const failing = handlerWith({
    kv,
    generate: async () => {
      throw new Error('timeout');
    },
  });
  await failing(scanRequest());
  const refund = kv.puts.at(-1);
  assert.equal(refund.value, '1', 'refund restores the previous count');
  assert.equal(refund.options.expirationTtl, 60 * 60 * 48);
});

test('a corrupt stored count fails closed', async () => {
  const kv = recordingKv({ 'quota:device-aaaa1111:2026-12-09': 'garbage' });
  const handler = handlerWith({ kv, now: () => new Date('2026-12-09T12:00:00.000Z') });

  const response = await handler(scanRequest());
  assert.equal(response.status, 429);
});

test('a failed chat call is refunded', async () => {
  let fail = true;
  const kv = recordingKv();
  const handler = handlerWith({
    kv,
    dailyLimit: 2,
    generate: async (input) => {
      if (input.kind === 'chat' && fail) {
        fail = false;
        throw new Error('model offline');
      }
      return input.kind === 'chat' ? { reply: 'Add salt.' } : scanResult();
    },
  });

  const failed = await handler(chatRequest());
  assert.equal(failed.status, 503);
  assert.equal(kv.store.size, 1);
  assert.equal([...kv.store.values()][0], '0', 'the failed chat costs nothing');

  const retried = await handler(chatRequest());
  const body = await retried.json();
  assert.equal(retried.status, 200);
  assert.equal(body.quota.remaining, 1);
});

test('an invalid image is rejected before any quota or model call', async () => {
  const kv = recordingKv();
  let modelCalls = 0;
  const handler = handlerWith({
    kv,
    generate: async () => {
      modelCalls += 1;
      return scanResult();
    },
  });

  const response = await handler(
    new Request('https://api.test/v1/scan', {
      method: 'POST',
      headers: { 'content-type': 'application/json', 'x-device-id': 'device-aaaa1111' },
      body: JSON.stringify({ image: { mimeType: 'image/png', data: IMAGE_BASE64 } }),
    }),
  );

  assert.equal(response.status, 400);
  assert.equal(modelCalls, 0);
  assert.equal(kv.store.size, 0);
});
