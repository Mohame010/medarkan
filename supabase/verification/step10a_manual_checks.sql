-- Step 10a manual checks for the development SQL Editor.
-- Do not run against production. Read each expected result before running.

-- PRE-APPLY. Expected: no rows. Stop if an object already exists.
select n.nspname as schema_name,c.relname as object_name,c.relkind
from pg_catalog.pg_class as c
join pg_catalog.pg_namespace as n on n.oid=c.relnamespace
where n.nspname='public' and c.relname in (
  'notification_preferences','device_tokens','notifications',
  'notification_push_daily_usage','notification_deliveries'
)
order by c.relname;

-- POST-APPLY. Expected: all five rows have relrowsecurity=true.
select c.relname,c.relrowsecurity
from pg_catalog.pg_class as c
join pg_catalog.pg_namespace as n on n.oid=c.relnamespace
where n.nspname='public' and c.relname in (
  'notification_preferences','device_tokens','notifications',
  'notification_push_daily_usage','notification_deliveries'
)
order by c.relname;

-- Expected: no policies. Tables are reachable only through RPCs.
select p.tablename,p.policyname,p.roles,p.cmd,p.qual,p.with_check
from pg_catalog.pg_policies as p
where p.schemaname='public' and p.tablename in (
  'notification_preferences','device_tokens','notifications',
  'notification_push_daily_usage','notification_deliveries'
)
order by p.tablename,p.policyname;

-- Expected: every value is false for anon and authenticated.
select r.rolname,t.table_name,
  has_table_privilege(r.rolname,t.table_name,'select') as can_select,
  has_table_privilege(r.rolname,t.table_name,'insert,update,delete') as can_write
from pg_catalog.pg_roles as r
cross join (values
  ('public.notification_preferences'),('public.device_tokens'),
  ('public.notifications'),('public.notification_push_daily_usage'),
  ('public.notification_deliveries')
) as t(table_name)
where r.rolname in ('anon','authenticated')
order by r.rolname,t.table_name;

-- Expected: authenticated can execute only client RPCs. service_role can
-- execute only claim_push_deliveries and complete_push_delivery among public
-- Step 10a functions. No PUBLIC or anon grants should appear.
select rp.grantee,rp.routine_schema,rp.routine_name,rp.privilege_type
from information_schema.routine_privileges as rp
where rp.routine_schema in ('public','private')
  and rp.routine_name in (
    'register_device_token','unregister_device_token',
    'get_my_notification_preferences','update_my_notification_preferences',
    'list_my_notifications','get_my_unread_notification_count',
    'mark_notification_read','mark_all_notifications_read',
    'claim_push_deliveries','complete_push_delivery',
    'notification_daily_cap','enqueue_notification'
  )
order by rp.routine_name,rp.routine_schema,rp.grantee;

-- Expected: four AFTER ROW triggers exist and are enabled.
select c.relname as table_name,t.tgname,
  pg_catalog.pg_get_triggerdef(t.oid) as definition
from pg_catalog.pg_trigger as t
join pg_catalog.pg_class as c on c.oid=t.tgrelid
join pg_catalog.pg_namespace as n on n.oid=c.relnamespace
where not t.tgisinternal and n.nspname='public'
  and t.tgname in (
    'notify_application_inserted','notify_application_status_changed',
    'notify_practitioner_verification_decided',
    'notify_pharmacy_verification_decided'
  )
order by c.relname,t.tgname;

-- Expected: no OUT column leaks event_key or user_id.
select p.specific_schema,p.specific_name,p.parameter_name,p.data_type
from information_schema.parameters as p
where p.specific_schema='public'
  and p.specific_name like 'list_my_notifications_%'
  and p.parameter_mode in ('OUT','INOUT')
order by p.ordinal_position;

-- FUNCTION SMOKE TEST. This transaction creates isolated fixtures and rolls
-- everything back. Expected results are documented before each statement.
begin;

insert into auth.users(id,email) values
  ('a9000000-0000-0000-0000-000000000001','s10-manual-one@example.com'),
  ('a9000000-0000-0000-0000-000000000002','s10-manual-two@example.com')
on conflict(id) do nothing;
update public.profiles as p set preferred_locale='en'
where p.id='a9000000-0000-0000-0000-000000000001';

set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"a9000000-0000-0000-0000-000000000001","role":"authenticated"}';

-- Expected: one row with all four values true.
select p.* from public.get_my_notification_preferences() as p;
-- Expected: both calls succeed.
select public.update_my_notification_preferences(true,true,true,true,true);
select public.register_device_token(
  'step10a-manual-fcm-token-000001','android');

set local role postgres;
-- Expected: one notification UUID. The payload contains only a safe job UUID.
select private.enqueue_notification(
  'a9000000-0000-0000-0000-000000000001',
  'new_application',
  'a9100000-0000-0000-0000-000000000001',
  'step10a-manual:new-application:1',
  jsonb_build_object(
    'job_id','a9200000-0000-0000-0000-000000000001'::uuid
  )
);

set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"a9000000-0000-0000-0000-000000000001","role":"authenticated"}';
-- Expected: one unread new_application row and count 1.
select n.* from public.list_my_notifications() as n;
select public.get_my_unread_notification_count();
-- Expected: count changes to zero, then mark-all returns zero.
select public.mark_notification_read(
  (select n.notification_id from public.list_my_notifications() as n limit 1)
);
select public.get_my_unread_notification_count();
select public.mark_all_notifications_read();

-- Expected: the block completes after observing invalid_filter.
do $check$
begin
  perform 1 from public.list_my_notifications(20,now(),null);
  raise exception 'expected_invalid_filter';
exception when raise_exception then
  if sqlerrm <> 'invalid_filter' then raise; end if;
end;
$check$;

rollback;

-- SERVICE DELIVERY SMOKE TEST. Run as database owner after creating a fresh
-- fixture with the preceding block but before rolling it back. Expected:
-- claim returns token/type/IDs/locale without user_id; completion changes the
-- claimed row to sent. Never copy a real token into shared logs.
-- set local role service_role;
-- create temp table step10a_claimed on commit drop as
-- select d.delivery_id from public.claim_push_deliveries(1) as d;
-- select public.complete_push_delivery(
--   (select c.delivery_id from step10a_claimed as c),'sent'
-- );

-- REAL EVENT CHECK. Replace IDs with dev fixtures and perform these actions
-- through the app, not direct table writes:
-- 1. Submit an application. Expected: owner gets one new_application inbox row.
-- 2. Shortlist it. Expected: applicant gets one application_status_changed row.
-- 3. Decide practitioner verification. Expected: practitioner decision row.
-- 4. Decide pharmacy verification. Expected: pharmacy-owner decision row.
-- 5. Repeat reads/refreshes. Expected: no duplicate notification event keys.

-- TWO-SESSION CLAIM CHECK. Prepare at least two pending deliveries. Run the
-- following transaction concurrently in Session A and B. Expected: each
-- session claims a different delivery immediately because of SKIP LOCKED.
-- begin;
-- set local role service_role;
-- select * from public.claim_push_deliveries(1);
-- Keep both transactions open, compare delivery_id, then rollback both.

-- Expected with representative data: keyset and outbox claim indexes are
-- available. Tiny dev tables may still choose a sequential scan.
explain (costs off)
select n.id from public.notifications as n
where n.user_id='00000000-0000-0000-0000-000000000000'::uuid
  and n.read_at is null
order by n.created_at desc,n.id desc limit 20;

explain (costs off)
select d.id from public.notification_deliveries as d
where d.status in ('pending','retry') and d.next_attempt_at<=now()
order by d.next_attempt_at,d.id limit 50;
