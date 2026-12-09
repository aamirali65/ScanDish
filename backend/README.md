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

The `GEMINI` binding is absent, so `/v1/scan` and `/v1/chat` answer
`503 AI_UNAVAILABLE`. That is expected before Phase 8. Unit tests inject a fake model.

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
  Invalid requests do not spend a scan. A failed model call is refunded.
- The daily limit is a product question and may change after beta.

## Files

- `src/index.js` — Worker entry, reads `env` bindings.
- `src/handlers.js` — routes, quota, model calls (`createHandler`).
- `src/validate.js` — limits, body/image validation, model output validation.
- `src/errors.js` — `AppError` and the JSON error shape.
- `test/` — 18 tests: validation branches, quota, refund, model failure, chat.
