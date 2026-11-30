import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'npm:@supabase/supabase-js@2.117.2';
import { constantTimeEqual } from '../_shared/constant_time.ts';
import { getFawaterakConfig } from '../_shared/fawaterak_config.ts';

async function computeHmacSha256Hex(secret: string, message: string): Promise<string> {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey(
    'raw',
    enc.encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const signature = await crypto.subtle.sign('HMAC', key, enc.encode(message));
  return Array.from(new Uint8Array(signature))
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

serve(async (req) => {
  if (req.method !== 'POST') {
    return new Response('Method not allowed', { status: 405 });
  }

  try {
    const config = getFawaterakConfig();
    if (!config.vendorKey) {
      return new Response(JSON.stringify({ error: 'vendor_key_not_configured' }), {
        status: 500,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const contentType = req.headers.get('content-type') || '';
    let payload: Record<string, unknown> = {};

    if (contentType.includes('application/json')) {
      payload = await req.json().catch(() => ({}));
    } else if (contentType.includes('application/x-www-form-urlencoded')) {
      const formText = await req.text();
      const params = new URLSearchParams(formText);
      for (const [key, val] of params.entries()) {
        payload[key] = val;
      }
    } else {
      // Fallback try JSON, then form
      const rawText = await req.text();
      try {
        payload = JSON.parse(rawText);
      } catch {
        const params = new URLSearchParams(rawText);
        for (const [key, val] of params.entries()) {
          payload[key] = val;
        }
      }
    }

    const invoiceId = payload['invoice_id'] ?? payload['InvoiceId'];
    const invoiceKey = payload['invoice_key'] ?? payload['InvoiceKey'];
    const paymentMethod = payload['payment_method'] ?? payload['PaymentMethod'];
    const invoiceStatus = String(payload['invoice_status'] ?? payload['InvoiceStatus'] ?? '').toLowerCase();
    const receivedHash = String(payload['hashKey'] ?? payload['hash_key'] ?? '');

    if (!invoiceId || !invoiceKey || !paymentMethod || !receivedHash) {
      return new Response(
        JSON.stringify({ error: 'missing_required_webhook_fields' }),
        { status: 400, headers: { 'Content-Type': 'application/json' } },
      );
    }

    // Official Fawaterak queryParam string:
    // InvoiceId={invoice_id}&InvoiceKey={invoice_key}&PaymentMethod={payment_method}
    const queryParam = `InvoiceId=${invoiceId}&InvoiceKey=${invoiceKey}&PaymentMethod=${paymentMethod}`;
    const calculatedHash = await computeHmacSha256Hex(config.vendorKey, queryParam);

    const isMatch = constantTimeEqual(
      calculatedHash.toLowerCase(),
      receivedHash.toLowerCase(),
    );

    if (!isMatch) {
      return new Response(
        JSON.stringify({ error: 'invalid_signature' }),
        { status: 401, headers: { 'Content-Type': 'application/json' } },
      );
    }

    // Hash is verified. Check invoice status.
    const isPaid = invoiceStatus === 'paid' || invoiceStatus === 'success' || invoiceStatus === '1';

    if (isPaid) {
      const supabaseUrl = Deno.env.get('SUPABASE_URL');
      const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
      if (!supabaseUrl || !serviceRoleKey) {
        return new Response(
          JSON.stringify({ error: 'database_configuration_error' }),
          { status: 500, headers: { 'Content-Type': 'application/json' } },
        );
      }

      const supabase = createClient(supabaseUrl, serviceRoleKey, {
        auth: { persistSession: false },
      });

      const parsedInvoiceId = Number(invoiceId);
      const { data: confirmedId, error: urgentError } = await supabase.rpc(
        'confirm_urgent_online_payment',
        {
          p_invoice_id: parsedInvoiceId,
        },
      );

      if (!urgentError) {
        return new Response(
          JSON.stringify({ success: true, confirmed_request_id: confirmedId }),
          { status: 200, headers: { 'Content-Type': 'application/json' } },
        );
      }

      const { data: subscriptionId, error: planError } = await supabase.rpc(
        'confirm_plan_online_payment_for_service',
        { p_invoice_id: parsedInvoiceId },
      );
      if (planError) {
        return new Response(
          JSON.stringify({ error: 'rpc_confirmation_failed' }),
          { status: 500, headers: { 'Content-Type': 'application/json' } },
        );
      }

      return new Response(
        JSON.stringify({ success: true, subscription_id: subscriptionId }),
        { status: 200, headers: { 'Content-Type': 'application/json' } },
      );
    }

    // If other status (e.g. pending, failed, refunded), acknowledge receipt
    return new Response(
      JSON.stringify({ success: true, status: invoiceStatus }),
      { status: 200, headers: { 'Content-Type': 'application/json' } },
    );
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : 'internal_error';
    return new Response(
      JSON.stringify({ error: 'internal_error', message }),
      { status: 500, headers: { 'Content-Type': 'application/json' } },
    );
  }
});
