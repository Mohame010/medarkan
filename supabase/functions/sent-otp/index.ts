import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type" };
const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });
const TTL_MS = 5 * 60 * 1000;
const RESEND_COOLDOWN_MS = 60 * 1000;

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
const randomOtp = () => {
  const bytes = new Uint32Array(1); crypto.getRandomValues(bytes);
  return String(100000 + (bytes[0] % 900000));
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
const sendWhatsApp = async (phone: string, code: string) => {
  const authkey = Deno.env.get("KALEMLY_AUTH_KEY") ?? "";
  const appkey = Deno.env.get("KALEMLY_APP_KEY") ?? "";
  if (!authkey || !appkey) throw new Error("Kalemly is not configured");
  const response = await fetch("https://whatsapp.kalemly.com/api/send-message", {
    method: "POST", headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ authkey, appkey, to: phone.replace(/[^0-9]/g, ""), type: "text", message: `كود التحقق الخاص بك في ميدأركان هو:\n\n*${code}*\n\nصالح لمدة 5 دقائق فقط.\nلا تشارك هذا الكود مع أي شخص.` }),
    signal: AbortSignal.timeout(9000),
  });
  if (!response.ok) throw new Error(`Kalemly returned ${response.status}`);
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);
  try {
    const url = Deno.env.get("SUPABASE_URL");
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!url || !serviceKey) return json({ error: "missing_supabase_config" }, 500);
    const body = await req.json();
    const phone = normalizePhone(String(body.phone ?? ""));
    const action = String(body.action ?? "send");
    const shouldCreateUser = body.shouldCreateUser === true;
    if (!phone || !["send", "resend"].includes(action)) return json({ error: "invalid_otp_request" }, 400);
    const admin = createClient(url, serviceKey, { auth: { persistSession: false } });
    const { data: otpFlag, error: otpFlagError } = await admin.from('app_config')
      .select('value_en').eq('key', 'otp_whatsapp_enabled').maybeSingle();
    if (otpFlagError || otpFlag?.value_en !== 'true') {
      return json({ error: 'otp_disabled', code: 'otp_disabled' }, 503);
    }
    const user = await findUser(admin, phone);
    if (action === "send" && shouldCreateUser && user) return json({ error: "phone_already_registered", code: "already_registered" }, 409);
    if (action === "send" && !shouldCreateUser && !user) return json({ error: "phone_not_registered", code: "user_not_found" }, 404);
    const { data: existing } = await admin.from("otp_verifications").select("created_at").eq("phone", phone).maybeSingle();
    if (action === "resend" && existing && Date.now() - new Date(existing.created_at).getTime() < RESEND_COOLDOWN_MS) return json({ error: "otp_rate_limited", retry_after_seconds: 60 }, 429);
    const code = randomOtp();
    const salt = Deno.env.get("OTP_HASH_SALT") ?? "medarkan-otp";
    const { error: saveError } = await admin.from("otp_verifications").upsert({ phone, code_hash: await sha256(`${phone}:${code}:${salt}`), expires_at: new Date(Date.now() + TTL_MS).toISOString(), attempts: 0, max_attempts: 5, blocked_until: null, created_at: new Date().toISOString() }, { onConflict: "phone" });
    if (saveError) throw saveError;
    await sendWhatsApp(phone, code);
    return json({ success: true, expires_in_seconds: TTL_MS / 1000, cooldown_seconds: 60 });
  } catch (error) {
    console.error("sent-otp failed", error);
    return json({ error: error instanceof Error ? error.message : String(error) }, 500);
  }
});
