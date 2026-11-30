import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'npm:@supabase/supabase-js@2.117.2';
import { corsHeaders, getFawaterakConfig } from '../_shared/fawaterak_config.ts';
import { isFawaterakInvoicePaid } from '../_shared/fawaterak_payment_status.ts';

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  const traceId = crypto.randomUUID();
  const respond = (body: Record<string, unknown>, status = 200) =>
    new Response(
      JSON.stringify({ ...body, trace_id: traceId }),
      {
        status,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      },
    );
  const log = (
    level: 'info' | 'warn' | 'error',
    event: string,
    details: Record<string, unknown> = {},
  ) => {
    console[level](JSON.stringify({
      service: 'fawaterak-check-status',
      event,
      trace_id: traceId,
      ...details,
    }));
  };

  try {
    const authHeader = req.headers.get('Authorization');
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      log('warn', 'authentication_failed', { reason: 'missing_bearer_token' });
      return respond({ error: 'unauthorized' }, 401);
    }

    const token = authHeader.replace('Bearer ', '').trim();
    const supabaseUrl = Deno.env.get('SUPABASE_URL');
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');

    if (!supabaseUrl || !serviceRoleKey) {
      log('error', 'configuration_missing', {
        has_supabase_url: Boolean(supabaseUrl),
        has_service_role_key: Boolean(serviceRoleKey),
      });
      return respond({ error: 'server_configuration_error' }, 500);
    }

    const supabase = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false },
    });

    const { data: { user }, error: authError } = await supabase.auth.getUser(token);
    if (authError || !user) {
      log('warn', 'authentication_failed', {
        reason: authError?.message ?? 'user_not_found',
      });
      return respond({ error: 'unauthorized' }, 401);
    }

    const body = await req.json().catch(() => ({}));
    const requestId = body.request_id;
    if (!requestId || typeof requestId !== 'string') {
      log('warn', 'invalid_request', { reason: 'invalid_request_id' });
      return respond({ error: 'invalid_request_id' }, 400);
    }
    log('info', 'check_started', { request_id: requestId });

    const { data: urgentReq, error: reqError } = await supabase
      .from('urgent_requests')
      .select('id, owner_id, status, payment_status, fawaterak_invoice_id')
      .eq('id', requestId)
      .eq('owner_id', user.id)
      .single();

    if (reqError || !urgentReq) {
      log('warn', 'request_lookup_failed', {
        request_id: requestId,
        database_error: reqError?.message ?? null,
      });
      return respond({ error: 'request_not_found' }, 404);
    }

    log('info', 'request_loaded', {
      request_id: requestId,
      request_status: urgentReq.status,
      payment_status: urgentReq.payment_status,
      invoice_id: urgentReq.fawaterak_invoice_id,
    });

    // If already marked as paid in DB
    if (urgentReq.payment_status === 'paid') {
      log('info', 'already_confirmed', { request_id: requestId });
      return respond({ is_paid: true, status: urgentReq.status });
    }

    // If no invoice attached yet
    if (!urgentReq.fawaterak_invoice_id) {
      log('warn', 'invoice_missing', { request_id: requestId });
      return respond({
        is_paid: false,
        status: urgentReq.status,
        reason: 'invoice_missing',
      });
    }

    // Securely query Fawaterak from the edge function
    const config = getFawaterakConfig();
    if (!config.apiKey) {
      log('error', 'configuration_missing', { missing: 'FAWATERAK_API_KEY' });
      return respond({ error: 'fawaterak_api_key_missing' }, 500);
    }

    log('info', 'provider_lookup_started', {
      request_id: requestId,
      invoice_id: urgentReq.fawaterak_invoice_id,
      provider_base_url: config.baseUrl,
    });

    const fawaterakRes = await fetch(
      `${config.baseUrl}/api/v2/getInvoiceData/${urgentReq.fawaterak_invoice_id}`,
      {
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          Authorization: `Bearer ${config.apiKey}`,
        },
      },
    );

    const fawaterakData = await fawaterakRes.json().catch(() => null);
    const providerData = fawaterakData?.data;
    const providerPaid = providerData?.paid ?? null;
    const providerInvoiceStatus = providerData?.invoice_status ??
      providerData?.invoiceStatus ?? null;
    const isProviderPaid = isFawaterakInvoicePaid(providerData);

    log(fawaterakRes.ok ? 'info' : 'error', 'provider_lookup_completed', {
      request_id: requestId,
      invoice_id: urgentReq.fawaterak_invoice_id,
      provider_http_status: fawaterakRes.status,
      provider_api_status: fawaterakData?.status ?? null,
      provider_paid: providerPaid,
      provider_invoice_status: providerInvoiceStatus,
      interpreted_as_paid: isProviderPaid,
      provider_message: fawaterakData?.message ?? null,
    });

    if (!fawaterakRes.ok || fawaterakData?.status !== 'success') {
      return respond({
        error: 'fawaterak_status_lookup_failed',
        provider_http_status: fawaterakRes.status,
        provider_status: fawaterakData?.status ?? null,
        provider_message: fawaterakData?.message ?? null,
      }, 502);
    }

    if (fawaterakRes.ok && fawaterakData?.status === 'success') {
      // The official getInvoiceData response reports payment using data.paid.
      // Keep accepting invoice_status as a compatibility fallback.
      if (isFawaterakInvoicePaid(fawaterakData.data)) {
        const { error: confirmError } = await supabase.rpc('confirm_urgent_online_payment', {
          p_invoice_id: urgentReq.fawaterak_invoice_id,
        });
        if (confirmError) {
          log('error', 'database_confirmation_failed', {
            request_id: requestId,
            invoice_id: urgentReq.fawaterak_invoice_id,
            database_error: confirmError.message,
            database_code: confirmError.code,
          });
          return respond({
            error: 'payment_confirmation_failed',
            confirmation_error: confirmError.message,
          }, 502);
        }
        log('info', 'payment_confirmed', {
          request_id: requestId,
          invoice_id: urgentReq.fawaterak_invoice_id,
        });
        return respond({ is_paid: true, status: 'live' });
      }
    }

    log('info', 'payment_not_confirmed_by_provider', {
      request_id: requestId,
      invoice_id: urgentReq.fawaterak_invoice_id,
      provider_paid: providerPaid,
      provider_invoice_status: providerInvoiceStatus,
    });
    return respond({
      is_paid: false,
      status: urgentReq.status,
      provider_paid: providerPaid,
      provider_invoice_status: providerInvoiceStatus,
    });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : 'internal_error';
    log('error', 'unhandled_error', { error: message });
    return respond({ error: 'internal_error', message }, 500);
  }
});
