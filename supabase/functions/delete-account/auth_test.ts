import { authenticateDeletionUser, type AuthClient } from './auth.ts';

function assert(value: unknown, message: string): asserts value {
  if (!value) throw new Error(message);
}

function token(claims: Record<string, unknown>): string {
  const encode = (value: Record<string, unknown>) => btoa(JSON.stringify(value))
    .replaceAll('+', '-').replaceAll('/', '_').replaceAll('=', '');
  return `${encode({ alg: 'none' })}.${encode(claims)}.signature`;
}

function client(userId: string | null, fails = false): AuthClient {
  return {
    auth: {
      getUser: async () => ({
        data: { user: userId === null ? null : { id: userId } },
        error: fails ? new Error('rejected') : null,
      }),
    },
  };
}

const userId = '10000000-0000-4000-8000-000000000001';
const sessionId = '20000000-0000-4000-8000-000000000002';

Deno.test('validated user and OTP claims produce deletion identity', async () => {
  const result = await authenticateDeletionUser(client(userId), token({
    sub: userId,
    role: 'authenticated',
    session_id: sessionId,
    aal: 'aal1',
    amr: [{ method: 'otp', timestamp: 1_800_000_000 }],
  }));
  assert(result?.userId === userId && result.sessionId === sessionId, 'identity');
  assert(result.otpAuthenticatedAt === '2027-01-15T08:00:00.000Z', 'OTP time');
});

Deno.test('server Auth rejection rejects invalid or expired tokens', async () => {
  const result = await authenticateDeletionUser(client(userId, true), token({
    sub: userId, role: 'authenticated', session_id: sessionId, aal: 'aal1',
    amr: [{ method: 'otp', timestamp: 1_800_000_000 }],
  }));
  assert(result === null, 'Auth rejection must win');
});

Deno.test('claim spoofing and missing OTP authentication are rejected', async () => {
  const spoofed = await authenticateDeletionUser(client(userId), token({
    sub: '30000000-0000-4000-8000-000000000003',
    role: 'authenticated', session_id: sessionId, aal: 'aal1',
    amr: [{ method: 'otp', timestamp: 1_800_000_000 }],
  }));
  const refreshedOnly = await authenticateDeletionUser(client(userId), token({
    sub: userId, role: 'authenticated', session_id: sessionId, aal: 'aal1',
    amr: [{ method: 'token_refresh', timestamp: 1_800_000_000 }],
  }));
  assert(spoofed === null && refreshedOnly === null, 'untrusted claims rejected');
});

