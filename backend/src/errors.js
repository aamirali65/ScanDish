/**
 * One error shape for every failure, so the Flutter client can switch on `code`
 * instead of parsing messages.
 */
export class AppError extends Error {
  constructor(code, message, status = 400) {
    super(message);
    this.code = code;
    this.status = status;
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
  return jsonResponse(
    {
      error: {
        code: known ? error.code : 'INTERNAL',
        message: known ? error.message : 'Something went wrong on the server.',
      },
    },
    known ? error.status : 500,
  );
}
