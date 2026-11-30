import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type" };
const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });
const normalizePhone = (value: string) => {
  const digits = value.replace(/[^0-9]/g, "");
  if (/^01\d{9}$/.test(digits)) return `+2${digits}`;
  if (/^20(1\d{9})$/.test(digits)) return `+${digits}`;
  if (/^1\d{9}$/.test(digits)) return `+20${digits}`;
  return null;
};
const sha256 = async (value: string) => {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(value));
  return Array.from(new Uint8Array(digest)).map((b) => b.toString(16).padStart(2, "0")).join("");
};
const findUser = async (admin: any, phone: string) => {
  for (let page = 1; page <= 20; page++) {
    const result = await admin.auth.admin.listUsers({ page, perPage: 1000 });
    if (result.error) throw result.error;
    const user = result.data.users.find(
      (candidate: any) => normalizePhone(String(candidate.phone ?? "")) === phone,
    );
    if (user || result.data.users.length < 1000) return user ?? null;
  }
  return null;
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);
  try {
    const url = Deno.env.get("SUPABASE_URL");
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    if (!url || !serviceKey || !anonKey) return json({ error: "missing_supabase_config" }, 500);
    const body = await req.json();
    const phone = normalizePhone(String(body.phone ?? ""));
    const code = String(body.code ?? "").trim();
    if (!phone || !/^\d{6}$/.test(code)) return json({ error: "invalid_otp_request" }, 400);
    const admin = createClient(url, serviceKey, { auth: { persistSession: false } });
    const { data: record, error: fetchError } = await admin.from("otp_verifications").select("id, code_hash, expires_at, attempts, max_attempts, blocked_until").eq("phone", phone).maybeSingle();
    if (fetchError) throw fetchError;
    if (!record) return json({ error: "otp_not_found", code: "otp_not_found" }, 404);
    if (record.blocked_until && new Date(record.blocked_until).getTime() > Date.now()) return json({ error: "otp_blocked", code: "otp_blocked" }, 429);
    if (record.attempts >= record.max_attempts) return json({ error: "otp_blocked", code: "otp_blocked" }, 429);
    if (new Date(record.expires_at).getTime() <= Date.now()) return json({ error: "otp_expired", code: "otp_expired" }, 410);
    const salt = Deno.env.get("OTP_HASH_SALT") ?? "medarkan-otp";
    if ((await sha256(`${phone}:${code}:${salt}`)) !== record.code_hash) {
      const attempts = record.attempts + 1;
      await admin.from("otp_verifications").update({ attempts, blocked_until: attempts >= record.max_attempts ? new Date(Date.now() + 10 * 60 * 1000).toISOString() : null }).eq("id", record.id);
      return json({ error: "invalid_otp", code: "invalid_otp" }, 400);
    }
    await admin.from("otp_verifications").delete().eq("id", record.id);
    let user = await findUser(admin, phone);
    if (!user) {
      const created = await admin.auth.admin.createUser({ phone, phone_confirm: true });
      if (created.error || !created.data.user) throw created.error ?? new Error("user_creation_failed");
      user = created.data.user;
    }
    // Supabase Auth rejects passwords longer than 72 characters.
    // One UUID plus a symbol is 37 characters and still provides
    // sufficient randomness for this one-time server-side sign-in.
    const temporaryPassword = `${crypto.randomUUID()}!`;
    const updated = await admin.auth.admin.updateUserById(user.id, { password: temporaryPassword, phone_confirm: true });
    if (updated.error) throw updated.error;
    const client = createClient(url, anonKey, { auth: { persistSession: false, autoRefreshToken: false } });
    const signedIn = await client.auth.signInWithPassword({ phone, password: temporaryPassword });
    if (signedIn.error || !signedIn.data.session) throw signedIn.error ?? new Error("session_creation_failed");
    return json({ success: true, session: signedIn.data.session, user: signedIn.data.user });
  } catch (error) {
    console.error("verify-otp failed", error);
    return json({ error: error instanceof Error ? error.message : String(error) }, 500);
  }
});
