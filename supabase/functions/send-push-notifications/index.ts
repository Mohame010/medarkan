import { createClient } from 'npm:@supabase/supabase-js@2.117.2';
import { handlePushRequest } from './handler.ts';
import { createTokenProvider, parseServiceAccount } from './oauth.ts';
import { parseDelivery, type DeliveryOutcome } from './payload.ts';
import { type PushOps } from './worker.ts';

function createOps(): PushOps {
  const url = Deno.env.get('SUPABASE_URL');
  const key = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  if (!url || !key) throw new Error('missing_supabase_config');
  const account = parseServiceAccount(Deno.env.get('FIREBASE_SERVICE_ACCOUNT_JSON'));
  const getAccessToken = createTokenProvider(account);
  const client = createClient(url, key, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  return {
    async claim(limit) {
      const { data, error } = await client.rpc('claim_push_deliveries', { p_limit: limit });
      if (error || !Array.isArray(data)) throw new Error('claim_error');
      const deliveries = data.map(parseDelivery);
      if (deliveries.some((item) => item === null)) throw new Error('invalid_claim_data');
      return deliveries.filter((item) => item !== null);
    },
    async send(message) {
      const accessToken = await getAccessToken();
      const response = await fetch(
        `https://fcm.googleapis.com/v1/projects/${account.projectId}/messages:send`,
        { method: 'POST', headers: { Authorization: `Bearer ${accessToken}`,
          'Content-Type': 'application/json' }, body: JSON.stringify(message),
          signal: AbortSignal.timeout(8_000) },
      );
      const body: unknown = await response.json().catch(() => null);
      return { status: response.status, body };
    },
    async complete(deliveryId, outcome: DeliveryOutcome) {
      const { error } = await client.rpc('complete_push_delivery', {
        p_delivery_id: deliveryId, p_outcome: outcome,
      });
      if (error) throw new Error('complete_error');
    },
    async cleanup() {
      const { error } = await client.rpc('cleanup_old_notifications', { p_limit: 100 });
      if (error) throw new Error('cleanup_error');
    },
  };
}

Deno.serve((request) => handlePushRequest(
  request,
  Deno.env.get('PUSH_CRON_SECRET'),
  createOps,
  (category) => console.error(category),
));
