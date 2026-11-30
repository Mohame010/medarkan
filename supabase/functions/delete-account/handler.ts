import { type AuthenticatedDeletionUser } from './auth.ts';
import { purgeAccountStorage, type StorageCleanupOps } from './storage_cleanup.ts';

const MAX_BODY_BYTES = 1024;
const CONFIRMATION = 'DELETE_MY_ACCOUNT';

export type ReservationResult =
  'allowed' | 'busy' | 'rate_limited' | 'recent_auth_required';

export type DeleteAccountOps = StorageCleanupOps & {
  authenticate: (token: string) => Promise<AuthenticatedDeletionUser | null>;
  reserve: (user: AuthenticatedDeletionUser) => Promise<ReservationResult>;
  deleteUser: (userId: string) => Promise<boolean>;
};

type ErrorCode = 'method_not_allowed' | 'invalid_request' | 'unauthorized' |
  'recent_auth_required' | 'rate_limited' | 'cleanup_incomplete' |
  'deletion_failed' | 'internal_error';

function errorResponse(code: ErrorCode, status: number): Response {
  return Response.json({ status: code }, { status });
}

async function readBoundedBody(request: Request): Promise<string | null> {
  const declaredLength = request.headers.get('content-length');
  if (declaredLength !== null) {
    const parsed = Number(declaredLength);
    if (!Number.isSafeInteger(parsed) || parsed < 0 || parsed > MAX_BODY_BYTES) return null;
  }
  if (request.body === null) return '';

  const reader = request.body.getReader();
  const decoder = new TextDecoder();
  let total = 0;
  let output = '';
  try {
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      total += value.byteLength;
      if (total > MAX_BODY_BYTES) {
        await reader.cancel();
        return null;
      }
      output += decoder.decode(value, { stream: true });
    }
    output += decoder.decode();
    return output;
  } finally {
    reader.releaseLock();
  }
}

async function hasValidConfirmation(request: Request): Promise<boolean> {
  const contentType = request.headers.get('content-type')?.split(';', 1)[0].trim().toLowerCase();
  if (contentType !== 'application/json') return false;
  const body = await readBoundedBody(request);
  if (body === null) return false;
  try {
    const value: unknown = JSON.parse(body);
    if (value === null || typeof value !== 'object' || Array.isArray(value)) return false;
    const object = value as Record<string, unknown>;
    return Object.keys(object).length === 1 && object.confirmation === CONFIRMATION;
  } catch {
    return false;
  }
}

function bearerToken(request: Request): string | null {
  const header = request.headers.get('authorization');
  if (header === null) return null;
  const match = /^Bearer ([^\s]+)$/.exec(header);
  return match?.[1] ?? null;
}

export async function handleDeleteAccountRequest(
  request: Request,
  createOps: () => DeleteAccountOps,
  logCategory: (category: string) => void,
): Promise<Response> {
  if (request.method !== 'POST') return errorResponse('method_not_allowed', 405);
  if (!await hasValidConfirmation(request)) return errorResponse('invalid_request', 400);

  const token = bearerToken(request);
  if (token === null) return errorResponse('unauthorized', 401);

  try {
    const ops = createOps();
    const user = await ops.authenticate(token);
    if (user === null) return errorResponse('unauthorized', 401);

    const reservation = await ops.reserve(user);
    if (reservation === 'recent_auth_required') {
      return errorResponse('recent_auth_required', 401);
    }
    if (reservation === 'busy' || reservation === 'rate_limited') {
      return errorResponse('rate_limited', 429);
    }

    const cleanup = await purgeAccountStorage(ops);
    if (!cleanup.complete) {
      logCategory(`storage_${cleanup.reason}`);
      return errorResponse('cleanup_incomplete', 503);
    }

    if (!await ops.deleteUser(user.userId)) {
      logCategory('auth_delete_failed');
      return errorResponse('deletion_failed', 503);
    }

    return Response.json({ status: 'deleted', storageObjectsDeleted: cleanup.deleted });
  } catch {
    logCategory('internal_error');
    return errorResponse('internal_error', 500);
  }
}

