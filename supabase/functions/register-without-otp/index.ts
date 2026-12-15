import { createClient } from 'npm:@supabase/supabase-js@2';

const headers = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Content-Type': 'application/json',
};
const json = (value: unknown, status = 200) =>
  new Response(JSON.stringify(value), { status, headers });

function normalizePhone(value: unknown): string | null {
  if (typeof value !== 'string') return null;
  const digits = value.replace(/[^0-9]/g, '');
  if (/^01\d{9}$/.test(digits)) return `+2${digits}`;
  if (/^20(1\d{9})$/.test(digits)) return `+${digits}`;
  return null;
}

function secretKey(): string | null {
  const keys = Deno.env.get('SUPABASE_SECRET_KEYS');
  if (keys) {
    try {
      const parsed = JSON.parse(keys) as Record<string, string>;
      if (parsed.default) return parsed.default;
    } catch {
      return null;
    }
  }
  return Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? null;
}

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers });
  if (request.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);
  const url = Deno.env.get('SUPABASE_URL');
  const serviceKey = secretKey();
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY');
  if (!url || !serviceKey || !anonKey) return json({ error: 'unavailable' }, 503);

  let body: Record<string, unknown>;
  try {
    body = await request.json();
  } catch {
    return json({ error: 'invalid_request' }, 400);
  }
  const phone = normalizePhone(body.phone);
  const password = body.password;
  const email = body.email == null ? undefined : String(body.email).trim().toLowerCase();
  if (!phone || typeof password !== 'string' || password.length < 8 ||
      password.length > 72 || /[\x00-\x1f\x7f]/.test(password) ||
      (email && !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email))) {
    return json({ error: 'invalid_input' }, 400);
  }

  const admin = createClient(url, serviceKey, { auth: { persistSession: false } });
  const { data: flags, error: flagsError } = await admin.from('app_config')
    .select('key,value_en').in('key', ['otp_whatsapp_enabled', 'otp_email_enabled']);
  if (flagsError) return json({ error: 'unavailable' }, 503);
  const enabled = Object.fromEntries((flags ?? []).map((row) => [row.key, row.value_en]));
  if (enabled.otp_whatsapp_enabled === 'true' || enabled.otp_email_enabled === 'true') {
    return json({ error: 'otp_required' }, 409);
  }

  const { data: limit, error: limitError } = await admin.rpc('reserve_otp_request', {
    p_identifier: phone, p_channel: 'phone',
  });
  if (limitError) return json({ error: 'unavailable' }, 503);
  const reservation = (limit as Array<Record<string, unknown>>)?.[0];
  if (!reservation || reservation.allowed !== true) {
    return json({ error: 'rate_limited' }, 429);
  }

  const created = await admin.auth.admin.createUser({
    phone, password, phone_confirm: true,
    ...(email ? { email, email_confirm: true } : {}),
  });
  if (created.error || !created.data.user) {
    await admin.rpc('confirm_otp_request', {
      p_reservation_id: reservation.reservation_id,
    });
    return json({ error: created.error?.message.includes('already')
      ? 'already_registered' : 'registration_failed' }, 409);
  }

  const publicClient = createClient(url, anonKey, { auth: { persistSession: false } });
  const signedIn = await publicClient.auth.signInWithPassword({ phone, password });
  if (signedIn.error || !signedIn.data.session) {
    await admin.auth.admin.deleteUser(created.data.user.id);
    return json({ error: 'registration_failed' }, 503);
  }
  await admin.rpc('confirm_otp_request', {
    p_reservation_id: reservation.reservation_id,
  });
  return json({ success: true, refresh_token: signedIn.data.session.refresh_token });
});
