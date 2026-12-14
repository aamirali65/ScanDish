# ScanDish AI Worker

Cloudflare Worker that validates scan and chat requests, enforces a daily quota, and
calls Gemini Flash. **Phase 5 only: local.** There is no deployment, no account and no
API key in this folder.

## Run locally

```bash
cd backend
npm install          # wrangler dev dependency only
npm test             # node --test, no network and no model
npx wrangler dev --local --port 8787
```

`wrangler dev --local` uses a local KV store under `.wrangler/` (gitignored). The
placeholder KV id in `wrangler.toml` is enough for local runs; Phase 8 replaces it.

## Smoke test

With the local server running in another terminal:

```bash
npm run smoke
# or against another port
SMOKE_BASE_URL=http://127.0.0.1:8788 npm run smoke
```

It checks health, scan, chat, validation errors (401, 415, 400, 405, 404) and the
quota 429 with `Retry-After` — 26 checks in total. Each run uses fresh device ids, so
you can run it many times. Exit code 1 means a check failed or the server is down.

`wrangler.toml` sets `AI_MODE = "mock"`, which uses a deterministic stub model
(`src/mock_gemini.js`). The full loop therefore works locally with no key. Remove
that variable (or set `AI_MODE = "live"`) in Phase 8, when the `GEMINI` binding is
added. Without mock mode and without a binding, AI routes answer `503 AI_UNAVAILABLE`.

## Contract

| Route | Method | Body | Success |
| --- | --- | --- | --- |
| `/health` | GET | — | `{ok, service, version, aiConfigured}` |
| `/v1/scan` | POST | `{image:{mimeType,data}}` (base64) | `{result:{ingredients,suggestedDishes,sauces,missingIngredients,cookingTime,calories}, quota:{limit,remaining}}` |
| `/v1/chat` | POST | `{message, ingredients?}` | `{reply, quota:{limit,remaining}}` |

Every request needs `x-device-id` (8–64 letters, digits or dashes) and
`content-type: application/json`.

## Errors

`{"error":{"code":"...","message":"..."}}`

| Code | Status | When |
| --- | --- | --- |
| `INVALID_DEVICE` | 401 | Header missing or malformed |
| `UNSUPPORTED_MEDIA_TYPE` | 415 | Body is not JSON |
| `PAYLOAD_TOO_LARGE` | 413 | Body over 6 MB or image over 4 MB |
| `INVALID_JSON` | 400 | Empty or unparsable JSON |
| `INVALID_PAYLOAD` | 400 | Wrong fields, bad base64, mime/bytes mismatch |
| `QUOTA_EXCEEDED` | 429 | Daily device limit reached |
| `AI_UNAVAILABLE` | 503 | No model binding, or the model failed |
| `AI_INVALID_OUTPUT` | 502 | Model answer failed validation |
| `NOT_FOUND` / `METHOD_NOT_ALLOWED` | 404 / 405 | Wrong path or method |

## Limits and quota

- 6 MB body, 4 MB decoded image, JPEG/PNG/WebP only; the bytes decide the real type.
- 30 ingredients, 60 characters per name, 1000-character chat message.
- Quota: `DAILY_SCAN_LIMIT` (default 5) per device per UTC day, stored in KV.
  Scans and chat share this budget, so it is 5 AI calls in total. Invalid requests
  spend nothing; a failed model call is refunded. The limit is a product question.
- Each day is a separate key (`quota:<device>:<UTC day>`) with a 48 h TTL, so the
  count resets at UTC midnight without a cleanup job. A corrupt stored value is
  treated as "limit reached" (fails closed).
- Success responses include `quota: {limit, remaining, resetsAt}`. A `429` also
  sends `Retry-After` with the seconds until the reset.
- The read-modify-write on KV is not atomic. A parallel burst can exceed the limit
  by a few calls; this is accepted (debt G21) until abuse appears.

## Files

- `src/index.js` — Worker entry, reads `env` bindings, chooses mock or live model.
- `src/handlers.js` — routes, quota, model calls (`createHandler`).
- `src/prompt.js` — system instruction, scan/chat prompt, JSON response schemas.
- `src/mock_gemini.js` — deterministic stub model for local runs and tests.
- `src/validate.js` — limits, body/image validation, model output validation.
- `src/errors.js` — `AppError` and the JSON error shape.
- `test/` — 36 tests: validation branches, quota rollover and isolation, refunds,
  model failure, prompt, stub model and chat.
- `scripts/smoke.js` — end-to-end HTTP checks against a running local Worker.
