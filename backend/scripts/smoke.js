#!/usr/bin/env node
/**
 * End-to-end smoke test against a running local Worker.
 *
 *   npm run smoke                     # uses http://127.0.0.1:8787
 *   SMOKE_BASE_URL=http://127.0.0.1:8788 npm run smoke
 *
 * It needs a server started with `npm run dev` (or `wrangler dev --local`).
 * Every run uses fresh device ids, so repeated runs are independent. Exit code 1
 * means at least one check failed.
 */

const BASE = (process.env.SMOKE_BASE_URL || 'http://127.0.0.1:8787').replace(/\/$/, '');
const RUN = `${Date.now()}-${Math.floor(Math.random() * 1000)}`;
const JPEG_BYTES = [0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46, 0x49, 0x46, 0x00, 0x01];
const IMAGE_BASE64 = Buffer.from(JPEG_BYTES).toString('base64');

let failures = 0;
let checks = 0;

function check(name, condition, detail = '') {
  checks += 1;
  if (condition) {
    console.log(`  PASS  ${name}`);
    return true;
  }
  failures += 1;
  console.log(`  FAIL  ${name}${detail ? ` — ${detail}` : ''}`);
  return false;
}

async function request(path, { method = 'GET', headers = {}, body } = {}) {
  const response = await fetch(`${BASE}${path}`, { method, headers, body });
  const text = await response.text();
  let json = null;
  try {
    json = text ? JSON.parse(text) : null;
  } catch {
    // A non-JSON body is a failure for every route we check.
  }
  return { status: response.status, headers: response.headers, json, text };
}

function scanBody() {
  return JSON.stringify({ image: { mimeType: 'image/jpeg', data: IMAGE_BASE64 } });
}

function jsonHeaders(device) {
  return {
    'content-type': 'application/json',
    ...(device ? { 'x-device-id': device } : {}),
  };
}

async function main() {
  console.log(`ScanDish Worker smoke test → ${BASE}\n`);

  console.log('health');
  const health = await request('/health');
  check('GET /health is 200', health.status === 200, `got ${health.status}`);
  check('health reports ok', health.json?.ok === true);
  check('health reports aiConfigured', typeof health.json?.aiConfigured === 'boolean');
  check('health reports aiMode', ['mock', 'live', 'off'].includes(health.json?.aiMode), health.json?.aiMode);

  console.log('\nscan');
  const scanDevice = `smoke-scan-${RUN}`;
  const scan1 = await request('/v1/scan', { method: 'POST', headers: jsonHeaders(scanDevice), body: scanBody() });
  check('valid scan is 200', scan1.status === 200, `got ${scan1.status}`);
  check('scan returns ingredients', Array.isArray(scan1.json?.result?.ingredients) && scan1.json.result.ingredients.length > 0);
  check('scan returns dishes', Array.isArray(scan1.json?.result?.suggestedDishes));
  check('scan returns a calorie number', typeof scan1.json?.result?.calories === 'number');
  check('scan returns quota.remaining', typeof scan1.json?.quota?.remaining === 'number');
  check('scan returns quota.resetsAt', /T00:00:00\.000Z$/.test(scan1.json?.quota?.resetsAt || ''));

  const scan2 = await request('/v1/scan', { method: 'POST', headers: jsonHeaders(scanDevice), body: scanBody() });
  check('second scan is 200', scan2.status === 200, `got ${scan2.status}`);
  check(
    'second scan uses one more call',
    scan2.json?.quota?.remaining === scan1.json?.quota?.remaining - 1,
    `${scan1.json?.quota?.remaining} → ${scan2.json?.quota?.remaining}`,
  );

  console.log('\nchat');
  const chatDevice = `smoke-chat-${RUN}`;
  const chat = await request('/v1/chat', {
    method: 'POST',
    headers: jsonHeaders(chatDevice),
    body: JSON.stringify({ message: 'What can I cook?', ingredients: ['Roma Tomato', 'Garlic'] }),
  });
  check('chat is 200', chat.status === 200, `got ${chat.status}`);
  check('chat returns a reply', typeof chat.json?.reply === 'string' && chat.json.reply.length > 0);
  check('chat reply names a scanned ingredient', /Roma Tomato/.test(chat.json?.reply || ''));
  check('chat spends the same budget', chat.json?.quota?.remaining === chat.json?.quota?.limit - 1);

  console.log('\nvalidation');
  const noDevice = await request('/v1/scan', { method: 'POST', headers: jsonHeaders(), body: scanBody() });
  check('missing device id is 401', noDevice.status === 401 && noDevice.json?.error?.code === 'INVALID_DEVICE', `got ${noDevice.status}`);

  const badJson = await request('/v1/scan', { method: 'POST', headers: jsonHeaders(`smoke-bad-${RUN}`), body: '{oops' });
  check('broken JSON is 400 INVALID_JSON', badJson.status === 400 && badJson.json?.error?.code === 'INVALID_JSON', `got ${badJson.status}`);

  const wrongType = await request('/v1/scan', {
    method: 'POST',
    headers: { 'content-type': 'text/plain', 'x-device-id': `smoke-bad-${RUN}` },
    body: scanBody(),
  });
  check('text/plain is 415', wrongType.status === 415, `got ${wrongType.status}`);

  const mismatched = await request('/v1/scan', {
    method: 'POST',
    headers: jsonHeaders(`smoke-bad-${RUN}`),
    body: JSON.stringify({ image: { mimeType: 'image/png', data: IMAGE_BASE64 } }),
  });
  check('mime mismatch is 400 INVALID_PAYLOAD', mismatched.status === 400 && mismatched.json?.error?.code === 'INVALID_PAYLOAD', `got ${mismatched.status}`);

  const wrongMethod = await request('/v1/scan');
  check('GET /v1/scan is 405', wrongMethod.status === 405 && wrongMethod.json?.error?.code === 'METHOD_NOT_ALLOWED', `got ${wrongMethod.status}`);

  const missingRoute = await request('/v1/nope');
  check('unknown route is 404', missingRoute.status === 404 && missingRoute.json?.error?.code === 'NOT_FOUND', `got ${missingRoute.status}`);

  console.log('\nquota');
  const quotaDevice = `smoke-quota-${RUN}`;
  let blocked = null;
  let allowed = 0;
  for (let attempt = 1; attempt <= 10; attempt += 1) {
    const response = await request('/v1/scan', {
      method: 'POST',
      headers: jsonHeaders(quotaDevice),
      body: scanBody(),
    });
    if (response.status === 429) {
      blocked = response;
      break;
    }
    if (response.status === 200) {
      allowed += 1;
    }
  }
  check('the quota eventually blocks', blocked !== null, `no 429 in 10 calls (${allowed} allowed)`);
  if (blocked) {
    check('429 code is QUOTA_EXCEEDED', blocked.json?.error?.code === 'QUOTA_EXCEEDED', blocked.json?.error?.code);
    check('429 sends Retry-After', Number(blocked.headers.get('retry-after')) > 0, blocked.headers.get('retry-after'));
  }
  check('allowed calls match the reported limit', allowed > 0 && allowed === 5, `${allowed} calls allowed`);

  console.log(`\n${checks - failures}/${checks} checks passed`);
  if (failures > 0) {
    process.exitCode = 1;
  }
}

main().catch((error) => {
  console.error('\nSmoke test could not finish:', error instanceof Error ? error.message : error);
  process.exitCode = 1;
});
