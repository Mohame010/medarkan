import { createClient, type SupabaseClient } from 'npm:@supabase/supabase-js@2';
import {
  handleSendEmailOtpRequest,
  type OtpReservation,
  type SendEmailOtpOps,
} from './handler.ts';

function secretKey(): string {
  const keys = Deno.env.get('SUPABASE_SECRET_KEYS');
  if (keys) {
    try {
      const parsed = JSON.parse(keys) as Record<string, string>;
      if (parsed.default) return parsed.default;
    } catch {
      console.error('[send-email-otp] invalid_SUPABASE_SECRET_KEYS');
    }
  }
  const legacy = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  if (legacy) return legacy;
  throw new Error('missing_supabase_secret_key');
}

function createOps(): SendEmailOtpOps {
  const supabaseUrl = Deno.env.get('SUPABASE_URL');
  const emailJsServiceId = Deno.env.get('EMAILJS_SERVICE_ID');
  const emailJsTemplateId = Deno.env.get('EMAILJS_TEMPLATE_ID');
  const emailJsPublicKey = Deno.env.get('EMAILJS_PUBLIC_KEY');
  const emailJsPrivateKey = Deno.env.get('EMAILJS_PRIVATE_KEY');
  if (
    !supabaseUrl ||
    !emailJsServiceId ||
    !emailJsTemplateId ||
    !emailJsPublicKey
  ) {
    throw new Error('missing_email_configuration');
  }

  const admin = createClient(supabaseUrl, secretKey(), {
    auth: { autoRefreshToken: false, persistSession: false },
  });

  return {
    reserve: (email) => reserve(admin, email),
    confirm: async (id) => {
      const { error } = await admin.rpc('confirm_otp_request', {
        p_reservation_id: id,
      });
      if (error) throw error;
    },
    release: async (id) => {
      const { error } = await admin.rpc('release_otp_request', {
        p_reservation_id: id,
      });
      if (error) throw error;
    },
    generateOtp: async (email) => {
      const { data, error } = await admin.auth.admin.generateLink({
        type: 'magiclink',
        email,
      });
      if (error) throw error;
      const otp = data.properties?.email_otp;
      if (typeof otp !== 'string') throw new Error('missing_email_otp');
      return otp;
    },
    sendEmail: async (email, otp, _reservationId) => {
      const payload: Record<string, unknown> = {
        service_id: emailJsServiceId,
        template_id: emailJsTemplateId,
        user_id: emailJsPublicKey,
        template_params: {
          to_email: email,
          otp,
          app_name: 'MedArkan',
          expires_in: 'a few minutes',
        },
      };
      if (emailJsPrivateKey) payload.accessToken = emailJsPrivateKey;

      const response = await fetch('https://api.emailjs.com/api/v1.0/email/send', {
        method: 'POST',
        headers: {
          'content-type': 'application/json',
        },
        body: JSON.stringify(payload),
      });
      if (!response.ok) {
        const detail = await response.text();
        console.error(
          '[send-email-otp] emailjs_error',
          response.status,
          detail.slice(0, 500),
        );
      }
      return response.ok;
    },
  };
}

async function reserve(
  admin: SupabaseClient,
  email: string,
): Promise<OtpReservation> {
  const { data, error } = await admin.rpc('reserve_otp_request', {
    p_identifier: email,
    p_channel: 'email',
  });
  if (error) throw error;
  const row = (data as Array<Record<string, unknown>>)[0];
  if (!row) throw new Error('missing_reservation');
  return {
    allowed: row.allowed === true,
    id: typeof row.reservation_id === 'string' ? row.reservation_id : null,
    retryAfterSeconds: typeof row.retry_after_seconds === 'number'
      ? Math.ceil(row.retry_after_seconds)
      : 0,
  };
}

Deno.serve(async (request) => {
  if (request.method !== 'OPTIONS') {
    try {
      const url = Deno.env.get('SUPABASE_URL');
      if (!url) throw new Error('missing_url');
      const admin = createClient(url, secretKey(), {
        auth: { persistSession: false },
      });
      const { data, error } = await admin.from('app_config')
        .select('value_en').eq('key', 'otp_email_enabled').maybeSingle();
      if (error || data?.value_en !== 'true') {
        return new Response(JSON.stringify({ status: 'email_service_unavailable' }), {
          status: 503,
          headers: { 'content-type': 'application/json',
            'access-control-allow-origin': '*' },
        });
      }
    } catch {
      return new Response(JSON.stringify({ status: 'email_service_unavailable' }), {
        status: 503,
        headers: { 'content-type': 'application/json',
          'access-control-allow-origin': '*' },
      });
    }
  }
  return handleSendEmailOtpRequest(request, createOps, (category) => {
    console.error(`[send-email-otp] ${category}`);
  });
});
