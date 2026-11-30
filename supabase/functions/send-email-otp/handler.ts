const MAX_BODY_BYTES = 512;
const EMAIL_PATTERN = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;
const CORS_HEADERS = {
  'access-control-allow-origin': '*',
  'access-control-allow-headers':
    'authorization, apikey, content-type, x-client-info',
  'access-control-allow-methods': 'POST, OPTIONS',
};

export type OtpReservation = {
  allowed: boolean;
  id: string | null;
  retryAfterSeconds: number;
};

export type SendEmailOtpOps = {
  reserve: (email: string) => Promise<OtpReservation>;
  confirm: (reservationId: string) => Promise<void>;
  release: (reservationId: string) => Promise<void>;
  generateOtp: (email: string) => Promise<string>;
  sendEmail: (
    email: string,
    otp: string,
    reservationId: string,
  ) => Promise<boolean>;
};

function json(
  body: Record<string, unknown>,
  status: number,
  headers: HeadersInit = {},
): Response {
  return Response.json(body, {
    status,
    headers: { ...CORS_HEADERS, 'cache-control': 'no-store', ...headers },
  });
}

async function readEmail(request: Request): Promise<string | null> {
  const contentType = request.headers.get('content-type')
    ?.split(';', 1)[0].trim().toLowerCase();
  if (contentType !== 'application/json') return null;

  const declaredLength = request.headers.get('content-length');
  if (declaredLength !== null) {
    const parsed = Number(declaredLength);
    if (!Number.isSafeInteger(parsed) || parsed < 0 || parsed > MAX_BODY_BYTES) {
      return null;
    }
  }

  const text = await request.text();
  if (new TextEncoder().encode(text).byteLength > MAX_BODY_BYTES) return null;

  try {
    const value: unknown = JSON.parse(text);
    if (value === null || typeof value !== 'object' || Array.isArray(value)) {
      return null;
    }
    const object = value as Record<string, unknown>;
    if (Object.keys(object).length !== 1 || typeof object.email !== 'string') {
      return null;
    }
    const email = object.email.trim().toLowerCase();
    return email.length <= 254 && EMAIL_PATTERN.test(email) ? email : null;
  } catch {
    return null;
  }
}

export async function handleSendEmailOtpRequest(
  request: Request,
  createOps: () => SendEmailOtpOps,
  logCategory: (category: string) => void,
): Promise<Response> {
  if (request.method === 'OPTIONS') {
    return new Response(null, { status: 204, headers: CORS_HEADERS });
  }
  if (request.method !== 'POST') {
    return json({ status: 'method_not_allowed' }, 405);
  }

  const email = await readEmail(request);
  if (email === null) return json({ status: 'invalid_request' }, 400);

  let reservationId: string | null = null;
  let ops: SendEmailOtpOps | null = null;
  try {
    ops = createOps();
    const reservation = await ops.reserve(email);
    if (!reservation.allowed || reservation.id === null) {
      return json({
        status: 'rate_limited',
        retry_after_seconds: Math.max(1, reservation.retryAfterSeconds),
      }, 429, {
        'retry-after': String(Math.max(1, reservation.retryAfterSeconds)),
      });
    }
    reservationId = reservation.id;

    const otp = await ops.generateOtp(email);
    if (!/^\d{6}$/.test(otp)) throw new Error('invalid_generated_otp');

    if (!await ops.sendEmail(email, otp, reservationId)) {
      await ops.release(reservationId);
      reservationId = null;
      logCategory('email_provider_unavailable');
      return json({ status: 'email_service_unavailable' }, 503);
    }

    await ops.confirm(reservationId);
    reservationId = null;
    return json({ status: 'sent' }, 200);
  } catch (error) {
    if (reservationId !== null) {
      try {
        await ops?.release(reservationId);
      } catch {
        // An unreleased reservation safely counts against the server limit.
      }
    }
    const message = error instanceof Error ? error.message : String(error);
    console.error('[send-email-otp] internal_error_detail', message);
    logCategory('email_otp_internal_error');
    return json({ status: 'email_service_unavailable' }, 503);
  }
}
