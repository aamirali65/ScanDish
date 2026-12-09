/**
 * One error shape for every failure, so the Flutter client can switch on `code`
 * instead of parsing messages.
 */
export class AppError extends Error {
  constructor(code, message, status = 400, headers = {}) {
    super(message);
    this.code = code;
    this.status = status;
    this.headers = headers;
  }
}

export function jsonResponse(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8' },
  });
}

export function errorResponse(error) {
  const known = error instanceof AppError;
  if (!known) {
    // Never leak internal details; the log line is the only place for the cause.
    console.error('unexpected_error', error instanceof Error ? error.message : String(error));
  }
  const headers = known ? error.headers : {};
  return new Response(
    JSON.stringify({
      error: {
        code: known ? error.code : 'INTERNAL',
        message: known ? error.message : 'Something went wrong on the server.',
      },
    }),
    {
      status: known ? error.status : 500,
      headers: { 'content-type': 'application/json; charset=utf-8', ...headers },
    },
  );
}
