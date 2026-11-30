import { handleDeleteAccountRequest, type DeleteAccountOps,
  type ReservationResult } from './handler.ts';
import { type AuthenticatedDeletionUser } from './auth.ts';

function assert(value: unknown, message: string): asserts value {
  if (!value) throw new Error(message);
}

const identity: AuthenticatedDeletionUser = {
  userId: '10000000-0000-4000-8000-000000000001',
  sessionId: '20000000-0000-4000-8000-000000000002',
  otpAuthenticatedAt: '2026-10-22T10:00:00.000Z',
  aal: 'aal1',
};

function request(body: unknown = { confirmation: 'DELETE_MY_ACCOUNT' },
  method = 'POST', token = 'valid.jwt.token'): Request {
  return new Request('https://example.invalid/delete-account', {
    method,
    headers: {
      'authorization': `Bearer ${token}`,
      'content-type': 'application/json',
    },
    body: method === 'POST' ? JSON.stringify(body) : undefined,
  });
}

function ops(overrides: Partial<DeleteAccountOps> = {}): DeleteAccountOps {
  return {
    authenticate: async () => identity,
    reserve: async () => 'allowed',
    list: async () => [],
    remove: async (names) => ({ deleted: names, error: false }),
    deleteUser: async () => true,
    ...overrides,
  };
}

Deno.test('only POST with exact confirmation is accepted', async () => {
  let created = 0;
  const factory = () => { created++; return ops(); };
  const get = await handleDeleteAccountRequest(request(undefined, 'GET'), factory, () => {});
  const missing = await handleDeleteAccountRequest(request({}), factory, () => {});
  const spoof = await handleDeleteAccountRequest(request({
    confirmation: 'DELETE_MY_ACCOUNT', userId: 'spoofed',
  }), factory, () => {});
  assert(get.status === 405 && missing.status === 400 && spoof.status === 400, 'rejected');
  assert(created === 0, 'privileged client not created');
});

Deno.test('oversized body is rejected before privileged work', async () => {
  let created = 0;
  const response = await handleDeleteAccountRequest(request({
    confirmation: 'DELETE_MY_ACCOUNT', padding: 'x'.repeat(1100),
  }), () => { created++; return ops(); }, () => {});
  assert(response.status === 400 && created === 0, 'bounded body');
});

Deno.test('missing and invalid tokens return one generic response', async () => {
  const noHeader = new Request('https://example.invalid/delete-account', {
    method: 'POST', headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ confirmation: 'DELETE_MY_ACCOUNT' }),
  });
  const missing = await handleDeleteAccountRequest(noHeader, () => ops(), () => {});
  const invalid = await handleDeleteAccountRequest(request(), () => ops({
    authenticate: async () => null,
  }), () => {});
  assert(missing.status === 401 && invalid.status === 401, 'unauthorized');
  assert(await missing.text() === await invalid.text(), 'same response');
});

Deno.test('stale recent-auth proof and rate limits stop before Storage', async () => {
  for (const reservation of ['recent_auth_required', 'busy', 'rate_limited'] as ReservationResult[]) {
    let listed = 0;
    const response = await handleDeleteAccountRequest(request(), () => ops({
      reserve: async () => reservation,
      list: async () => { listed++; return []; },
    }), () => {});
    assert(response.status === (reservation === 'recent_auth_required' ? 401 : 429), reservation);
    assert(listed === 0, 'no Storage work');
  }
});

Deno.test('Storage cleanup failure never deletes the Auth user', async () => {
  let deleted = 0;
  const response = await handleDeleteAccountRequest(request(), () => ops({
    list: async () => ['user/file.jpg'],
    remove: async () => ({ deleted: [], error: true }),
    deleteUser: async () => { deleted++; return true; },
  }), () => {});
  assert(response.status === 503 && deleted === 0, 'Auth remains');
});

Deno.test('Auth deletion failure is retryable and never reports success', async () => {
  const response = await handleDeleteAccountRequest(request(), () => ops({
    deleteUser: async () => false,
  }), () => {});
  assert(response.status === 503, 'deletion failed');
  assert((await response.json() as { status: string }).status === 'deletion_failed', 'stable error');
});

Deno.test('success returns only status and a generic count', async () => {
  const response = await handleDeleteAccountRequest(request(), () => ops(), () => {});
  const body = await response.json() as Record<string, unknown>;
  assert(response.status === 200, 'success');
  assert(Object.keys(body).sort().join(',') === 'status,storageObjectsDeleted', 'safe fields');
  assert(body.status === 'deleted' && body.storageObjectsDeleted === 0, 'safe values');
});

Deno.test('logs and responses never include token, user ID, or object path', async () => {
  const secretToken = 'sensitive.jwt.value';
  const objectName = `${identity.userId}/batch/selfie.jpg`;
  const logs: string[] = [];
  const response = await handleDeleteAccountRequest(request(undefined, 'POST', secretToken),
    () => ops({
      list: async () => [objectName],
      remove: async () => { throw new Error(`${secretToken} ${objectName}`); },
    }), (category) => logs.push(category));
  const output = await response.text();
  for (const sensitive of [secretToken, identity.userId, objectName]) {
    assert(!output.includes(sensitive) && !logs.join(' ').includes(sensitive), 'sanitized');
  }
});
