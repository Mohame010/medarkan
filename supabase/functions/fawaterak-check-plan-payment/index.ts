import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'npm:@supabase/supabase-js@2.117.2';
import { corsHeaders, getFawaterakConfig } from '../_shared/fawaterak_config.ts';
import { isFawaterakInvoicePaid } from '../_shared/fawaterak_payment_status.ts';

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

    const supabase = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false },
    });
    const token = authHeader.slice('Bearer '.length).trim();
    const { data: { user }, error: authError } = await supabase.auth.getUser(token);
    if (authError || !user) return json({ error: 'unauthorized' }, 401);

    const body = await req.json().catch(() => ({}));
    const orderId = body.order_id;
    if (typeof orderId !== 'string' ||
      !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(orderId)) {
      return json({ error: 'invalid_order_id' }, 400);
    }

    const { data: order, error: orderError } = await supabase
      .from('plan_purchase_orders')
      .select('id,status,fawaterak_invoice_id,subscription_id')
      .eq('id', orderId)
      .eq('user_id', user.id)
      .single();
    if (orderError || !order) return json({ error: 'order_not_found' }, 404);
    if (order.status === 'paid') return json({ is_paid: true, status: 'paid' });
    if (!order.fawaterak_invoice_id) {
      return json({ is_paid: false, status: order.status, reason: 'invoice_missing' });
    }

    const config = getFawaterakConfig();
    if (!config.apiKey) return json({ error: 'fawaterak_api_key_missing' }, 500);
    const providerResponse = await fetch(
      `${config.baseUrl}/api/v2/getInvoiceData/${order.fawaterak_invoice_id}`,
      {
        headers: {
          Accept: 'application/json',
          'Content-Type': 'application/json',
          Authorization: `Bearer ${config.apiKey}`,
        },
      },
    );
    const providerData = await providerResponse.json().catch(() => null);
    if (!providerResponse.ok || providerData?.status !== 'success') {
      return json({ error: 'fawaterak_status_lookup_failed' }, 502);
    }
    if (!isFawaterakInvoicePaid(providerData.data)) {
      return json({ is_paid: false, status: order.status });
    }

    const { error: confirmError } = await supabase.rpc(
      'confirm_plan_online_payment_for_service',
      { p_invoice_id: order.fawaterak_invoice_id },
    );
    if (confirmError) return json({ error: 'payment_confirmation_failed' }, 502);
    return json({ is_paid: true, status: 'paid' });
  } catch {
    return json({ error: 'internal_error' }, 500);
  }
});
