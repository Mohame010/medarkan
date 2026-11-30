-- pgTAP structural and security regression checks for Step 13.
-- Business-flow and concurrency checks are in the manual verification file.
begin;
select * from no_plan();

select ok(exists(select 1 from information_schema.columns
  where table_schema='public' and table_name='urgent_requests'
    and column_name='center_code'),
  'Urgent requests have a structured center code');
select ok(to_regprocedure(
  'public.create_urgent_coverage_request(uuid,text,timestamptz,integer,integer,text,text)'
) is null, 'Legacy urgent coverage creation cannot omit structured location');
select ok(has_function_privilege('authenticated',
  'public.create_urgent_coverage_request(uuid,text,timestamptz,integer,integer,text,text,text,text)',
  'execute'), 'Owners can create urgent coverage with structured location');

select ok(c.relrowsecurity,'RLS enabled on '||c.relname)
from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace
where n.nspname='public' and c.relname in (
  'urgent_requests','urgent_responses','urgent_audit',
  'urgent_notification_daily_usage','app_config'
);

select ok(not has_table_privilege('anon',t.name,'select,insert,update,delete'),
  'Anon has no access to '||t.name)
from (values
  ('public.urgent_requests'),('public.urgent_responses'),
  ('public.urgent_audit'),('public.urgent_notification_daily_usage')
) t(name);

select ok(not has_table_privilege('authenticated','public.urgent_responses','select,insert,update,delete'),
  'Authenticated clients cannot access urgent responses directly');
select ok(not has_table_privilege('authenticated','public.urgent_audit','select,insert,update,delete'),
  'Authenticated clients cannot access urgent audit directly');

select ok(not has_function_privilege('anon','public.create_urgent_request(uuid,text,timestamptz,integer,integer,text)','execute'),
  'Anon cannot create urgent requests');
select ok(not has_function_privilege('anon','public.respond_to_urgent_request(uuid,integer,boolean,text)','execute'),
  'Anon cannot respond to urgent requests');
select ok(not has_function_privilege('authenticated','private.expire_urgent_requests()','execute'),
  'Authenticated callers cannot run expiry');
select ok(has_function_privilege('service_role','private.expire_urgent_requests()','execute'),
  'Service role can run bounded expiry');
select ok(not has_function_privilege('authenticated','private.cleanup_urgent_notification_usage(integer)','execute'),
  'Authenticated callers cannot clean urgent notification counters');
select ok(has_function_privilege('service_role','private.cleanup_urgent_notification_usage(integer)','execute'),
  'Service role can clean urgent notification counters');

select is((select urgent_extra_price_piasters from public.plans where code='owner_pay_per_request'),15000,
  'Baseline placeholder price is 150 EGP');
select is((select urgent_included from public.plans where code='owner_plus_month'),1,
  'Owner Plus contains one urgent credit');
select is((select urgent_included from public.plans where code='owner_pro_month'),3,
  'Owner Pro contains three urgent credits');
select is(private.urgent_free_attempt_limit(),3,
  'Default pay-per-request owners receive three free attempts');

select unlike(
  pg_get_functiondef('private.create_urgent_request(uuid,text,timestamptz,integer,integer,text)'::regprocedure),
  '%status in (''awaiting_payment'',''live'',''matched'')%',
  'A matched request does not block creating the next urgent request');
select unlike(
  pg_get_functiondef('private.cancel_urgent_request(uuid)'::regprocedure),
  '%status not in (''awaiting_payment'',''live'',''matched'')%',
  'A matched request cannot be cancelled');
select unlike(
  pg_get_functiondef('private.create_urgent_request(uuid,text,timestamptz,integer,integer,text)'::regprocedure),
  '%raise exception ''too_many_requests_today''%',
  'Reaching the daily included limit does not block a paid request');
select like(
  pg_get_functiondef('private.create_urgent_request(uuid,text,timestamptz,integer,integer,text)'::regprocedure),
  '%else ''online'' end%',
  'Priced urgent requests use online payment');
select ok(
  not has_function_privilege('authenticated','public.attach_fawaterak_invoice(uuid,bigint,text)','execute'),
  'Authenticated clients cannot attach Fawaterak invoices');
select ok(
  not has_function_privilege('anon','public.attach_fawaterak_invoice(uuid,bigint,text)','execute'),
  'Anonymous clients cannot attach Fawaterak invoices');
select ok(
  has_function_privilege('service_role','public.attach_fawaterak_invoice(uuid,bigint,text)','execute'),
  'The invoice Edge Function can attach a Fawaterak invoice');
select ok(
  not has_function_privilege('authenticated','public.confirm_urgent_online_payment(bigint,integer)','execute'),
  'Authenticated clients cannot confirm online payments');
select ok(
  not has_function_privilege('anon','public.confirm_urgent_online_payment(bigint,integer)','execute'),
  'Anonymous clients cannot confirm online payments');
select ok(
  has_function_privilege('service_role','public.confirm_urgent_online_payment(bigint,integer)','execute'),
  'The webhook and status Edge Functions can confirm online payments');
select ok(
  exists(
    select 1 from pg_catalog.pg_indexes i
    where i.schemaname='public' and i.indexname='uq_urgent_requests_active_pharmacy'
      and i.indexdef like '%awaiting_payment%' and i.indexdef like '%live%'
      and i.indexdef not like '%matched%'
  ),
  'Only unpaid or live requests block the pharmacy from creating another request');

select ok(exists(select 1 from information_schema.columns where table_schema='public'
  and table_name='notification_preferences' and column_name='urgent_requests_push'),
  'Urgent notification preference exists');
select ok(exists(select 1 from pg_catalog.pg_constraint where conname='notifications_event_type_check'
  and pg_get_constraintdef(oid) like '%urgent_request_new%'),
  'Notification event check includes urgent requests');

select ok(exists(select 1 from pg_catalog.pg_constraint
  where conname='urgent_requests_duration_hours_check'
    and pg_get_constraintdef(oid) like '%12%'),
  'Urgent requests allow 12-hour shifts');
select like(
  pg_get_functiondef('private.create_urgent_request(uuid,text,timestamptz,integer,integer,text)'::regprocedure),
  '%not in (2, 4, 8, 12)%',
  'Urgent request validation accepts 12-hour shifts');
select like(
  pg_get_functiondef('private.claim_push_deliveries(integer)'::regprocedure),
  '%matched_response_id is null%',
  'Push retries stop after the owner chooses a pharmacist');
select unlike(
  pg_get_functiondef('private.count_live_urgent_requests()'::regprocedure),
  '%governorate_id = v_gov%',
  'The urgent topic count covers nationwide requests');
select like(
  pg_get_functiondef('private.register_device_token(text,text)'::regprocedure),
  '%urgent_request_new%',
  'A newly registered device receives still-actionable urgent notifications');
select ok(
  not has_function_privilege(
    'authenticated','private.enqueue_urgent_request_notification(uuid,uuid)','execute'
  ),
  'Clients cannot call the urgent push enqueue helper');

select * from finish();
rollback;
