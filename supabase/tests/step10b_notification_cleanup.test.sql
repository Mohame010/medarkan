-- pgTAP tests for Step 10b bounded notification retention cleanup.
-- Execution: supabase test db

begin;
select * from no_plan();

select ok(not has_function_privilege(
  'authenticated','public.cleanup_old_notifications(integer)','execute'),
  'Authenticated cannot run notification cleanup');
select ok(has_function_privilege(
  'service_role','public.cleanup_old_notifications(integer)','execute'),
  'Service role can run notification cleanup');

insert into auth.users (id,email) values
  ('b0000000-0000-4000-8000-000000000001','s10b-cleanup@example.com')
on conflict (id) do nothing;

insert into public.device_tokens (id,user_id,token,platform,created_at,last_seen_at)
values (
  'b1000000-0000-4000-8000-000000000001',
  'b0000000-0000-4000-8000-000000000001',
  'cleanup-fcm-token-000000000000001','android',now()-interval '200 days',now()
);

insert into public.notifications (
  id,user_id,event_type,entity_id,event_key,data,read_at,created_at
) values
  ('b2000000-0000-4000-8000-000000000001',
   'b0000000-0000-4000-8000-000000000001','new_application',
   'b3000000-0000-4000-8000-000000000001','s10b:old-read','{}',
   now()-interval '100 days',now()-interval '100 days'),
  ('b2000000-0000-4000-8000-000000000002',
   'b0000000-0000-4000-8000-000000000001','new_application',
   'b3000000-0000-4000-8000-000000000002','s10b:old-pending','{}',
   null,now()-interval '200 days');

insert into public.notification_deliveries (
  id,notification_id,device_token_id,user_id,status,attempts,
  next_attempt_at,lease_expires_at,sent_at,created_at,updated_at
) values
  ('b4000000-0000-4000-8000-000000000001',
   'b2000000-0000-4000-8000-000000000001',
   'b1000000-0000-4000-8000-000000000001',
   'b0000000-0000-4000-8000-000000000001','sent',1,
   now()-interval '100 days',null,now()-interval '100 days',
   now()-interval '100 days',now()-interval '100 days'),
  ('b4000000-0000-4000-8000-000000000002',
   'b2000000-0000-4000-8000-000000000002',
   'b1000000-0000-4000-8000-000000000001',
   'b0000000-0000-4000-8000-000000000001','pending',0,
   now()-interval '1 minute',null,null,
   now()-interval '200 days',now()-interval '200 days');

insert into public.notification_push_daily_usage (
  user_id,usage_date,push_count,updated_at
) values (
  'b0000000-0000-4000-8000-000000000001',
  (now() at time zone 'Africa/Cairo')::date-60,2,now()-interval '60 days'
);

set local role service_role;
select lives_ok($$ select * from public.cleanup_old_notifications(100) $$,
  'Service role can execute bounded cleanup');

set local role postgres;
select is((select count(*)::integer from public.notifications as n
  where n.id='b2000000-0000-4000-8000-000000000001'),0,
  'Old read notification is deleted');
select is((select count(*)::integer from public.notifications as n
  where n.id='b2000000-0000-4000-8000-000000000002'),1,
  'Notification with pending delivery is retained');
select is((select count(*)::integer from public.notification_deliveries as d
  where d.id='b4000000-0000-4000-8000-000000000002'),1,
  'Pending delivery is retained');
select is((select count(*)::integer from public.notification_push_daily_usage as u
  where u.user_id='b0000000-0000-4000-8000-000000000001'),0,
  'Old daily usage is deleted');

select * from finish();
rollback;
