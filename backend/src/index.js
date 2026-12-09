import { createHandler } from './handlers.js';
import { createMockGemini } from './mock_gemini.js';

/**
 * Cloudflare Worker entry point. Runs locally with `wrangler dev --local`.
 *
 * Bindings:
 * - SCAN_QUOTA: KV namespace for the per-device daily quota.
 * - GEMINI: optional service binding with a `generate(input)` method. Added in
 *   Phase 8 together with the key.
 * - AI_MODE: "mock" uses the deterministic stub model. Local default.
 * - DAILY_SCAN_LIMIT: plain variable, default 5.
 */
export default {
  async fetch(request, env) {
    const limit = Number(env?.DAILY_SCAN_LIMIT);
    const mock = env?.AI_MODE === 'mock';
    const gemini = mock ? createMockGemini() : (env.GEMINI ?? null);

    const handler = createHandler({
      kv: env.SCAN_QUOTA,
      gemini,
      dailyLimit: Number.isFinite(limit) && limit > 0 ? limit : 5,
      aiMode: mock ? 'mock' : env.GEMINI ? 'live' : 'off',
    });
    return handler(request);
  },
};
