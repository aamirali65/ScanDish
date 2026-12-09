import { createHandler } from './handlers.js';

/**
 * Cloudflare Worker entry point. Runs locally with `wrangler dev --local`.
 *
 * Bindings:
 * - SCAN_QUOTA: KV namespace for the per-device daily quota.
 * - GEMINI: optional service binding with a `generate(input)` method. It is not
 *   configured in Phase 5, so AI requests answer 503 instead of calling a model.
 * - DAILY_SCAN_LIMIT: plain variable, default 5.
 */
export default {
  async fetch(request, env) {
    const limit = Number(env?.DAILY_SCAN_LIMIT);
    const handler = createHandler({
      kv: env.SCAN_QUOTA,
      gemini: env.GEMINI ?? null,
      dailyLimit: Number.isFinite(limit) && limit > 0 ? limit : 5,
    });
    return handler(request);
  },
};
