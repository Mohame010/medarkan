import {
  handleSendEmailOtpRequest,
  type SendEmailOtpOps,
} from './handler.ts';

function assert(value: unknown, message: string): asserts value {
  if (!value) throw new Error(message);
}

function request(body: unknown = { email: 'User@Example.com' }): Request {
  return new Request('https://example.invalid/send-email-otp', {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify(body),
  });
}

function ops(overrides: Partial<SendEmailOtpOps> = {}): SendEmailOtpOps {
  return {
    reserve: async () => ({
      allowed: true,
      id: '10000000-0000-4000-8000-000000000001',
      retryAfterSeconds: 0,
    }),
    confirm: async () => {},
    release: async () => {},
    generateOtp: async () => '123456',
    sendEmail: async () => true,
    ...overrides,
  };
}

Deno.test('rejects malformed requests before privileged work', async () => {
  let created = 0;
  const factory = () => { created++; return ops(); };
  const invalid = await handleSendEmailOtpRequest(
    request({ email: 'bad', extra: true }), factory, () => {},
  );
  const get = await handleSendEmailOtpRequest(
    new Request('https://example.invalid', { method: 'GET' }), factory, () => {},
  );
  assert(invalid.status === 400 && get.status === 405, 'request rejected');
  assert(created === 0, 'no privileged work');
});

Deno.test('answers browser preflight without privileged work', async () => {
  let created = 0;
  const response = await handleSendEmailOtpRequest(
    new Request('https://example.invalid', { method: 'OPTIONS' }),
    () => { created++; return ops(); },
    () => {},
  );
  assert(response.status === 204 && created === 0, 'safe preflight');
  assert(response.headers.get('access-control-allow-origin') === '*', 'cors');
});

Deno.test('server rate limit returns retry time and sends nothing', async () => {
  let sent = 0;
  const response = await handleSendEmailOtpRequest(request(), () => ops({
    reserve: async () => ({ allowed: false, id: null, retryAfterSeconds: 125 }),
    sendEmail: async () => { sent++; return true; },
  }), () => {});
  const body = await response.json() as Record<string, unknown>;
  assert(response.status === 429, 'rate limited');
  assert(body.retry_after_seconds === 125 && sent === 0, 'retry returned');
});

Deno.test('provider failure releases reservation and returns fallback status', async () => {
  let released = 0;
  const response = await handleSendEmailOtpRequest(request(), () => ops({
    sendEmail: async () => false,
    release: async () => { released++; },
  }), () => {});
  const body = await response.json() as Record<string, unknown>;
  assert(response.status === 503 && released === 1, 'released');
  assert(body.status === 'email_service_unavailable', 'stable status');
});

Deno.test('success confirms the reservation without exposing the OTP', async () => {
  let confirmed = 0;
  const response = await handleSendEmailOtpRequest(request(), () => ops({
    confirm: async () => { confirmed++; },
  }), () => {});
  const output = await response.text();
  assert(response.status === 200 && confirmed === 1, 'confirmed');
  assert(output.includes('sent') && !output.includes('123456'), 'safe response');
});
