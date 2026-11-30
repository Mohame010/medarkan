import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'npm:@supabase/supabase-js@2.117.2';
import { corsHeaders, getFawaterakConfig } from '../_shared/fawaterak_config.ts';

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get('Authorization');
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return new Response(
        JSON.stringify({ error: 'unauthorized' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const token = authHeader.replace('Bearer ', '').trim();
    const supabaseUrl = Deno.env.get('SUPABASE_URL');
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');

    if (!supabaseUrl || !serviceRoleKey) {
      return new Response(
        JSON.stringify({ error: 'server_configuration_error' }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const config = getFawaterakConfig();
    if (!config.apiKey) {
      return new Response(
        JSON.stringify({ error: 'fawaterak_api_key_missing' }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const supabase = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false },
    });

    const { data: { user }, error: authError } = await supabase.auth.getUser(token);
    if (authError || !user) {
      return new Response(
        JSON.stringify({ error: 'unauthorized' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const body = await req.json().catch(() => ({}));
    const requestId = body.request_id;
    if (!requestId || typeof requestId !== 'string') {
      return new Response(
        JSON.stringify({ error: 'invalid_request_id' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    // Retrieve urgent request owned by user
    const { data: urgentReq, error: reqError } = await supabase
      .from('urgent_requests')
      .select('id, owner_id, price_piasters, status, payment_status, payment_method, owner_contact_phone, starts_at')
      .eq('id', requestId)
      .eq('owner_id', user.id)
      .single();

    if (reqError || !urgentReq) {
      return new Response(
        JSON.stringify({ error: 'request_not_found' }),
        { status: 404, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    if (
      urgentReq.status !== 'awaiting_payment' ||
      urgentReq.payment_status !== 'awaiting' ||
      urgentReq.payment_method !== 'online' ||
      urgentReq.price_piasters <= 0
    ) {
      return new Response(
        JSON.stringify({ error: 'invalid_request_state', status: urgentReq.status, payment_status: urgentReq.payment_status }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    if (new Date(urgentReq.starts_at) <= new Date()) {
      return new Response(
        JSON.stringify({ error: 'request_expired' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    // Retrieve user profile for customer name
    const { data: profile } = await supabase
      .from('profiles')
      .select('full_name')
      .eq('id', user.id)
      .single();

    const fullName = (profile?.full_name || 'Pharmacy Owner').trim();
    const nameParts = fullName.split(/\s+/);
    const firstName = nameParts[0] || 'Pharmacy';
    const lastName = nameParts.slice(1).join(' ') || 'Owner';

    const cartTotalNumber = (urgentReq.price_piasters / 100).toFixed(2);

    const fawaterakPayload = {
      cartTotal: cartTotalNumber,
      currency: 'EGP',
      customer: {
        first_name: firstName,
        last_name: lastName,
        email: user.email || 'customer@medarkan.app',
        phone: urgentReq.owner_contact_phone || '01000000000',
        address: 'Egypt',
      },
      cartItems: [
        {
          name: 'Urgent Pharmacist Service',
          price: cartTotalNumber,
          quantity: '1',
        },
      ],
      redirectionUrls: {
        successUrl: config.successUrl,
        failUrl: config.failUrl,
        pendingUrl: config.pendingUrl,
      },
      payLoad: urgentReq.id,
    };

    const fawaterakRes = await fetch(`${config.baseUrl}/api/v2/createInvoiceLink`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${config.apiKey}`,
      },
      body: JSON.stringify(fawaterakPayload),
    });

    const fawaterakData = await fawaterakRes.json().catch(() => null);
    if (!fawaterakRes.ok || !fawaterakData || fawaterakData.status !== 'success' || !fawaterakData.data?.url) {
      return new Response(
        JSON.stringify({
          error: 'fawaterak_invoice_creation_failed',
          details: fawaterakData?.message || 'Failed to create invoice with Fawaterak',
        }),
        { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const paymentUrl = fawaterakData.data.url;
    const invoiceId = fawaterakData.data.invoiceId;
    const invoiceKey = fawaterakData.data.invoiceKey;

    // Attach invoice to urgent request in database
    const { error: attachError } = await supabase.rpc('attach_fawaterak_invoice', {
      p_request_id: urgentReq.id,
      p_invoice_id: invoiceId,
      p_invoice_key: String(invoiceKey),
    });

    if (attachError) {
      return new Response(
        JSON.stringify({ error: 'failed_to_attach_invoice', details: attachError.message }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    return new Response(
      JSON.stringify({
        success: true,
        payment_url: paymentUrl,
        invoice_id: invoiceId,
        invoice_key: invoiceKey,
        order_id: urgentReq.id,
      }),
      { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : 'internal_error';
    return new Response(
      JSON.stringify({ error: 'internal_error', message }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  }
});
