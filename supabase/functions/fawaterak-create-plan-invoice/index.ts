import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'npm:@supabase/supabase-js@2.117.2';
import { corsHeaders, getFawaterakConfig } from '../_shared/fawaterak_config.ts';

const json = (body: Record<string, unknown>, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });

serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });
  if (req.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);

  try {
    const authHeader = req.headers.get('Authorization');
    if (!authHeader?.startsWith('Bearer ')) return json({ error: 'unauthorized' }, 401);

    const supabaseUrl = Deno.env.get('SUPABASE_URL');
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
    if (!supabaseUrl || !serviceRoleKey) {
      return json({ error: 'server_configuration_error' }, 500);
    }

    const config = getFawaterakConfig();
    if (!config.apiKey) return json({ error: 'fawaterak_api_key_missing' }, 500);

    const token = authHeader.slice('Bearer '.length).trim();
    const supabase = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false },
    });
    const { data: { user }, error: authError } = await supabase.auth.getUser(token);
    if (authError || !user) return json({ error: 'unauthorized' }, 401);

    const body = await req.json().catch(() => ({}));
    const planCode = body.plan_code;
    if (typeof planCode !== 'string' || !/^[a-z0-9_]{3,64}$/.test(planCode)) {
      return json({ error: 'invalid_plan_code' }, 400);
    }

    const { data: orderRows, error: orderError } = await supabase.rpc(
      'create_plan_purchase_order_for_service',
      { p_user_id: user.id, p_plan_code: planCode },
    );
    const order = Array.isArray(orderRows) ? orderRows[0] : orderRows;
    if (orderError || !order) {
      return json({ error: orderError?.message ?? 'plan_not_found' }, 400);
    }
    if (order.payment_url && order.invoice_id) {
      return json({
        success: true,
        payment_url: order.payment_url,
        invoice_id: order.invoice_id,
        order_id: order.order_id,
      });
    }

    const { data: profile } = await supabase
      .from('profiles')
      .select('full_name')
      .eq('id', user.id)
      .single();
    const fullName = String(profile?.full_name || 'Med Arkan User').trim();
    const parts = fullName.split(/\s+/);
    const amount = (Number(order.amount_piasters) / 100).toFixed(2);
    const planName = String(order.plan_name_en || planCode);

    const providerResponse = await fetch(`${config.baseUrl}/api/v2/createInvoiceLink`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${config.apiKey}`,
      },
      body: JSON.stringify({
        cartTotal: amount,
        currency: 'EGP',
        customer: {
          first_name: parts[0] || 'Med',
          last_name: parts.slice(1).join(' ') || 'Arkan',
          email: user.email || 'customer@medarkan.app',
          phone: user.phone || '01000000000',
          address: 'Egypt',
        },
        cartItems: [{ name: planName, price: amount, quantity: '1' }],
        redirectionUrls: {
          successUrl: config.successUrl,
          failUrl: config.failUrl,
          pendingUrl: config.pendingUrl,
        },
        payLoad: `plan:${order.order_id}`,
      }),
    });
    const providerData = await providerResponse.json().catch(() => null);
    if (!providerResponse.ok || providerData?.status !== 'success' || !providerData?.data?.url) {
      return json({ error: 'fawaterak_invoice_creation_failed' }, 502);
    }

    const invoiceId = Number(providerData.data.invoiceId);
    const invoiceKey = String(providerData.data.invoiceKey || '');
    const paymentUrl = String(providerData.data.url);
    const { error: attachError } = await supabase.rpc(
      'attach_plan_fawaterak_invoice_for_service',
      {
        p_order_id: order.order_id,
        p_invoice_id: invoiceId,
        p_invoice_key: invoiceKey,
        p_payment_url: paymentUrl,
      },
    );
    if (attachError) return json({ error: 'failed_to_attach_invoice' }, 500);

    return json({
      success: true,
      payment_url: paymentUrl,
      invoice_id: invoiceId,
      order_id: order.order_id,
    });
  } catch {
    return json({ error: 'internal_error' }, 500);
  }
});
