import { AppError, errorResponse, jsonResponse } from './errors.js';
import {
  byteLength,
  readDeviceId,
  readJsonBody,
  validateChatOutput,
  validateChatPayload,
  validateScanOutput,
  validateScanPayload,
  LIMITS,
} from './validate.js';

/**
 * Builds the request handler from injected dependencies, so tests never touch a
 * real KV namespace or a real model.
 *
 * @param {object} deps
 * @param {{ get(key: string): Promise<string|null>, put(key: string, value: string, options?: object): Promise<void> }} deps.kv
 * @param {{ generate(input: object): Promise<object> } | null} deps.gemini
 * @param {number} deps.dailyLimit
 * @param {() => Date} [deps.now]
 */
export function createHandler({ kv, gemini, dailyLimit, now = () => new Date(), aiMode }) {
  const mode = aiMode ?? (gemini ? 'live' : 'off');
  const TTL_SECONDS = 60 * 60 * 48;

  function nextReset(day) {
    const reset = new Date(`${day}T00:00:00.000Z`);
    reset.setUTCDate(reset.getUTCDate() + 1);
    return reset;
  }

  async function consumeQuota(deviceId) {
    const day = now().toISOString().slice(0, 10);
    const key = `quota:${deviceId}:${day}`;
    const stored = Number(await kv.get(key));
    // A missing key starts the day at 0. A corrupt value fails closed, so bad
    // stored data cannot hand out free calls.
    const used = Number.isFinite(stored) && stored >= 0 ? stored : dailyLimit;
    if (used >= dailyLimit) {
      const resetAt = nextReset(day);
      const seconds = Math.max(Math.ceil((resetAt.getTime() - now().getTime()) / 1000), 1);
      throw new AppError('QUOTA_EXCEEDED', `You have used all ${dailyLimit} AI calls for today.`, 429, {
        'retry-after': String(seconds),
      });
    }
    const next = used + 1;
    await kv.put(key, String(next), { expirationTtl: TTL_SECONDS });
    return { key, previous: used, next, day };
  }

  async function refundQuota(quota) {
    await kv.put(quota.key, String(quota.previous), { expirationTtl: TTL_SECONDS });
  }

  async function handleScan(request) {
    const deviceId = readDeviceId(request);
    const body = await readJsonBody(request);
    const image = validateScanPayload(body);

    if (!gemini) {
      throw new AppError('AI_UNAVAILABLE', 'The AI service is not configured on this server.', 503);
    }

    const quota = await consumeQuota(deviceId);
    let raw;
    try {
      raw = await gemini.generate({
        kind: 'scan',
        mimeType: image.mimeType,
        dataBase64: image.dataBase64,
      });
    } catch (error) {
      // A failed model call does not cost the user a scan.
      await refundQuota(quota);
      if (error instanceof AppError) throw error;
      throw new AppError('AI_UNAVAILABLE', 'The AI service did not answer. Please try again.', 503);
    }

    const result = validateScanOutput(raw);
    return jsonResponse({
      result,
      quota: quotaState(quota.next, quota.day),
    });
  }

  async function handleChat(request) {
    const deviceId = readDeviceId(request);
    const body = await readJsonBody(request);
    const payload = validateChatPayload(body);

    if (!gemini) {
      throw new AppError('AI_UNAVAILABLE', 'The AI service is not configured on this server.', 503);
    }

    const quota = await consumeQuota(deviceId);
    let raw;
    try {
      raw = await gemini.generate({
        kind: 'chat',
        message: payload.message,
        ingredients: payload.ingredients,
      });
    } catch (error) {
      await refundQuota(quota);
      if (error instanceof AppError) throw error;
      throw new AppError('AI_UNAVAILABLE', 'The AI service did not answer. Please try again.', 503);
    }

    const reply = validateChatOutput(raw);
    return jsonResponse({ ...reply, quota: quotaState(quota.next, quota.day) });
  }

  function quotaState(used, day) {
    return {
      limit: dailyLimit,
      remaining: Math.max(dailyLimit - used, 0),
      resetsAt: nextReset(day).toISOString(),
    };
  }

  return async function handle(request) {
    const url = new URL(request.url);
    try {
      if (url.pathname === '/health') {
        if (request.method !== 'GET') {
          throw new AppError('METHOD_NOT_ALLOWED', 'Use GET for /health.', 405);
        }
        return jsonResponse({
          ok: true,
          service: 'scandish-api',
          version: '0.1.0',
          aiConfigured: Boolean(gemini),
          aiMode: mode,
        });
      }
      if (url.pathname === '/v1/scan') {
        if (request.method !== 'POST') {
          throw new AppError('METHOD_NOT_ALLOWED', 'Use POST for /v1/scan.', 405);
        }
        return await handleScan(request);
      }
      if (url.pathname === '/v1/chat') {
        if (request.method !== 'POST') {
          throw new AppError('METHOD_NOT_ALLOWED', 'Use POST for /v1/chat.', 405);
        }
        return await handleChat(request);
      }
      throw new AppError('NOT_FOUND', 'No route matches this path.', 404);
    } catch (error) {
      return errorResponse(error);
    }
  };
}

export { LIMITS, byteLength };
