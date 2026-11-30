import { createClient } from 'npm:@supabase/supabase-js@2.117.2';
import { authenticateDeletionUser } from './auth.ts';
import { handleDeleteAccountRequest, type DeleteAccountOps,
  type ReservationResult } from './handler.ts';
import { isCanonicalObjectName } from './storage_cleanup.ts';

const BUCKET = 'pharmacist-verification';
const NETWORK_TIMEOUT_MS = 8_000;

function createOps(): DeleteAccountOps {
  const url = Deno.env.get('SUPABASE_URL');
  const key = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  if (!url || !key) throw new Error('missing_config');

  const client = createClient(url, key, {
    auth: { persistSession: false, autoRefreshToken: false },
    global: {
      fetch: (input, init) => fetch(input, {
        ...init,
        signal: AbortSignal.timeout(NETWORK_TIMEOUT_MS),
      }),
    },
  });

  let userId: string | null = null;
  return {
    async authenticate(token) {
      const authenticated = await authenticateDeletionUser(client, token);
      userId = authenticated?.userId ?? null;
      return authenticated;
    },
    async reserve(user) {
      const { data, error } = await client.rpc('reserve_account_deletion', {
        p_user_id: user.userId,
        p_session_id: user.sessionId,
        p_otp_authenticated_at: user.otpAuthenticatedAt,
        p_aal: user.aal,
      });
      if (error || !['allowed', 'busy', 'rate_limited', 'recent_auth_required'].includes(data)) {
        throw new Error('reservation_error');
      }
      return data as ReservationResult;
    },
    async list(afterName, limit) {
      if (userId === null) throw new Error('unauthenticated');
      const { data, error } = await client.rpc('list_account_storage_objects', {
        p_user_id: userId,
        p_after_name: afterName,
        p_limit: limit,
      });
      if (error || !Array.isArray(data) || !data.every((name) => typeof name === 'string')) {
        throw new Error('list_error');
      }
      if (data.some((name) => !isCanonicalObjectName(userId!, name))) {
        throw new Error('prefix_error');
      }
      return data as string[];
    },
    async remove(names) {
      if (userId === null) throw new Error('unauthenticated');
      if (names.length === 0 || names.some((name) => !isCanonicalObjectName(userId!, name))) {
        throw new Error('prefix_error');
      }
      const { data, error } = await client.storage.from(BUCKET).remove(names);
      return {
        deleted: Array.isArray(data)
          ? data.map((item) => item.name).filter((name): name is string => typeof name === 'string')
          : [],
        error: error !== null,
      };
    },
    async deleteUser(targetUserId) {
      if (userId === null || targetUserId !== userId) return false;
      const { error } = await client.auth.admin.deleteUser(targetUserId, false);
      return error === null;
    },
  };
}

Deno.serve((request) => handleDeleteAccountRequest(
  request,
  createOps,
  (category) => console.error(category),
));

