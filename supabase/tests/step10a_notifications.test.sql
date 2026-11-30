-- pgTAP tests for Step 10a notification inbox and transactional push outbox.
-- Execution: supabase test db

begin;
select * from no_plan();

insert into auth.users (id,email) values
  ('a0000000-0000-0000-0000-000000000001','s10-owner@example.com'),
  ('a0000000-0000-0000-0000-000000000002','s10-applicant@example.com'),
  ('a0000000-0000-0000-0000-000000000003','s10-other@example.com'),
  ('a0000000-0000-0000-0000-000000000004','s10-cap@example.com')
on conflict (id) do nothing;

update public.profiles as p set preferred_locale = case
  when p.id='a0000000-0000-0000-0000-000000000002' then 'en'
  else 'ar' end
where p.id in (
  'a0000000-0000-0000-0000-000000000001',
  'a0000000-0000-0000-0000-000000000002',
  'a0000000-0000-0000-0000-000000000003',
  'a0000000-0000-0000-0000-000000000004'
);

select ok(c.relrowsecurity,'RLS enabled on '||c.relname)
from pg_catalog.pg_class as c
join pg_catalog.pg_namespace as n on n.oid=c.relnamespace
where n.nspname='public' and c.relname in (
  'notification_preferences','device_tokens','notifications',
  'notification_push_daily_usage','notification_deliveries'
);

select ok(not has_table_privilege('authenticated',t.name,'select,insert,update,delete'),
  'Authenticated has no direct access to '||t.name)
from (values
  ('public.notification_preferences'),('public.device_tokens'),
  ('public.notifications'),('public.notification_push_daily_usage'),
  ('public.notification_deliveries')
) as t(name);

select ok(not has_function_privilege(
  'authenticated','public.claim_push_deliveries(integer)','execute'),
  'Authenticated cannot claim push deliveries');
select ok(has_function_privilege(
  'service_role','public.claim_push_deliveries(integer)','execute'),
  'Service role can claim push deliveries');

set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"a0000000-0000-0000-0000-000000000001","role":"authenticated"}';

select results_eq(
  $$ select p.push_enabled,p.new_application_push,
       p.application_status_push,p.verification_push,p.urgent_requests_push
     from public.get_my_notification_preferences() as p $$,
  $$ values(true,true,true,true,true) $$,
  'Missing preference row returns enabled defaults');
select lives_ok($$ select public.register_device_token(
  'owner-fcm-token-000000000001','android') $$,
  'Owner can register an Android token');
select throws_ok($$ select public.register_device_token('short','android') $$,
  null,'invalid_token','Short tokens are rejected');
select throws_ok($$ select public.register_device_token(
  'owner-fcm-token-000000000002','ios') $$,
  null,'invalid_platform','Step 10a accepts Android tokens only');

select lives_ok($$ select public.update_my_notification_preferences(
  true,true,true,true,true) $$,'Owner can persist notification preferences');
select throws_ok($$ select count(*) from public.notifications $$,
  '42501',null,'Inbox table cannot be read directly');

set local role postgres;
select is((select count(*)::integer from public.device_tokens as t
  where t.user_id='a0000000-0000-0000-0000-000000000001'),1,
  'Registered token belongs to the caller');

insert into public.governorates (id,name_ar,name_en,is_active)
overriding system value values (994,'محافظة إشعارات','Notifications Governorate',true)
on conflict (id) do update set is_active=true;
insert into public.pharmacies (
  id,owner_id,name,license_holder_name,manager_name,license_number,
  governorate_id,address,status
) values (
  'a1000000-0000-0000-0000-000000000001',
  'a0000000-0000-0000-0000-000000000001','صيدلية إشعارات',
  'مالك صيدلية إشعارات','مدير صيدلية إشعارات','S10-NOTIFY',994,
  'عنوان صيدلية إشعارات صالح للاختبار','verified'
);
insert into public.jobs (
  id,pharmacy_id,owner_id,title,description,target_role,employment_type,
  governorate_id,status,expires_at
) values (
  'a2000000-0000-0000-0000-000000000001',
  'a1000000-0000-0000-0000-000000000001',
  'a0000000-0000-0000-0000-000000000001','Notification job',
  'A valid notification integration test description','both','full_time',
  994,'open',now()+interval '7 days'
);
insert into public.applications (
  id,job_id,applicant_id,pharmacy_id,owner_id,status,quota_source,
  applicant_snapshot,job_snapshot,consented_at
) values (
  'a3000000-0000-0000-0000-000000000001',
  'a2000000-0000-0000-0000-000000000001',
  'a0000000-0000-0000-0000-000000000002',
  'a1000000-0000-0000-0000-000000000001',
  'a0000000-0000-0000-0000-000000000001','submitted','free',
  '{"kind":"pharmacist"}','{"title":"Notification job"}',now()
);

select is((select count(*)::integer from public.notifications as n
  where n.user_id='a0000000-0000-0000-0000-000000000001'
    and n.event_type='new_application'),1,
  'Application insert creates one owner inbox event');
select is((select count(*)::integer from public.notification_deliveries as d
  join public.notifications as n on n.id=d.notification_id
  where n.entity_id='a3000000-0000-0000-0000-000000000001'),1,
  'Application insert creates one delivery for the owner token');
select ok(not exists (
  select 1 from public.notifications as n
  where n.data ?| array['phone','email','full_name','reason_code','token']
),'Inbox event payloads contain no sensitive fields');

set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"a0000000-0000-0000-0000-000000000002","role":"authenticated"}';
select lives_ok($$ select public.register_device_token(
  'applicant-fcm-token-000000001','android') $$,
  'Applicant can register a token');
set local role postgres;
select throws_ok($$
  insert into public.notification_deliveries(
    notification_id,device_token_id,user_id
  ) select n.id,t.id,'a0000000-0000-0000-0000-000000000001'::uuid
    from public.notifications as n
    cross join public.device_tokens as t
    where n.user_id='a0000000-0000-0000-0000-000000000001'
      and t.user_id='a0000000-0000-0000-0000-000000000002'
    limit 1
$$,'23503',null,'Composite owner keys reject cross-account deliveries');
set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"a0000000-0000-0000-0000-000000000002","role":"authenticated"}';
select lives_ok($$ select public.update_my_notification_preferences(
  true,true,false,true,true) $$,'Applicant can disable application-status push');

set local role postgres;
update public.applications as a set status='shortlisted'
where a.id='a3000000-0000-0000-0000-000000000001';
select is((select count(*)::integer from public.notifications as n
  where n.user_id='a0000000-0000-0000-0000-000000000002'
    and n.event_type='application_status_changed'),1,
  'Status transition always creates an applicant inbox event');
select is((select count(*)::integer from public.notification_deliveries as d
  join public.notifications as n on n.id=d.notification_id
  where n.user_id='a0000000-0000-0000-0000-000000000002'),0,
  'Disabled category suppresses push delivery only');

insert into public.verification_requests (
  id,user_id,kind,document_type,status,upload_batch_id,challenge_code,
  challenge_expires_at,consented_at
) values (
  'a4000000-0000-0000-0000-000000000001',
  'a0000000-0000-0000-0000-000000000002','pharmacist','syndicate_card',
  'rejected','a4100000-0000-0000-0000-000000000001','ABC239',
  now()+interval '30 minutes',now()
);
insert into public.verification_audit (request_id,actor_id,action,reason_code)
values (
  'a4000000-0000-0000-0000-000000000001',
  'a0000000-0000-0000-0000-000000000003','rejected','other'
);
select is((select count(*)::integer from public.notifications as n
  where n.user_id='a0000000-0000-0000-0000-000000000002'
    and n.event_type='practitioner_verification_decided'),1,
  'Practitioner decision audit creates an inbox event');
select is((select count(*)::integer from public.notification_deliveries as d
  join public.notifications as n on n.id=d.notification_id
  where n.event_type='practitioner_verification_decided'),1,
  'Verification push is independent of the application-status preference');

insert into public.pharmacy_verification_requests (
  id,pharmacy_id,user_id,applicant_relation,applicant_id_type,
  applicant_full_name,status,upload_batch_id,challenge_code,
  challenge_expires_at,consented_at
) values (
  'a5000000-0000-0000-0000-000000000001',
  'a1000000-0000-0000-0000-000000000001',
  'a0000000-0000-0000-0000-000000000001','manager','national_id',
  'مدير صيدلية إشعارات','rejected',
  'a5100000-0000-0000-0000-000000000001','ABC239',
  now()+interval '30 minutes',now()
);
insert into public.pharmacy_verification_audit (
  request_id,actor_id,action,reason_code
) values (
  'a5000000-0000-0000-0000-000000000001',
  'a0000000-0000-0000-0000-000000000003','rejected','other'
);
select is((select count(*)::integer from public.notifications as n
  where n.user_id='a0000000-0000-0000-0000-000000000001'
    and n.event_type='pharmacy_verification_decided'),1,
  'Pharmacy decision audit creates an owner inbox event');

-- The cap user gets 21 inbox events but only 20 push events on the Cairo day.
insert into public.device_tokens (user_id,token,platform) values (
  'a0000000-0000-0000-0000-000000000004',
  'cap-user-fcm-token-00000000001','android'
);
select private.enqueue_notification(
  'a0000000-0000-0000-0000-000000000004','new_application',
  extensions.gen_random_uuid(),'cap-test:'||n,
  jsonb_build_object('job_id','a2000000-0000-0000-0000-000000000001'::uuid)
)
from generate_series(1,21) as n;
select is((select count(*)::integer from public.notifications as n
  where n.user_id='a0000000-0000-0000-0000-000000000004'),21,
  'Daily cap never removes inbox events');
select is((select count(*)::integer from public.notifications as n
  where n.user_id='a0000000-0000-0000-0000-000000000004'
    and n.push_enqueued),20,'Daily noisy push cap is 20');

set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"a0000000-0000-0000-0000-000000000001","role":"authenticated"}';
select results_eq(
  $$ select n.event_type from public.list_my_notifications() as n
     order by n.created_at,n.event_type $$,
  $$ values('new_application'::text),
            ('pharmacy_verification_decided'::text) $$,
  'Owner inbox RPC exposes only the two owner events');
select is(public.get_my_unread_notification_count(),2,
  'Unread count includes both owner events');
select lives_ok($$ select public.mark_notification_read(
  (select n.notification_id from public.list_my_notifications() as n limit 1)) $$,
  'Owner can mark own notification read');
select is(public.get_my_unread_notification_count(),1,
  'Reading one notification decrements unread count');
select is(public.mark_all_notifications_read(),1,
  'Mark-all reads the remaining owner event');
select throws_ok($$ select public.mark_notification_read(
  (select n.id from public.notifications as n
   where n.user_id='a0000000-0000-0000-0000-000000000002' limit 1)) $$,
  '42501',null,'Direct subquery cannot bypass table permissions');
select throws_ok($$ select * from public.list_my_notifications(20,now(),null) $$,
  null,'invalid_filter','Partial keyset cursor is rejected');

-- Moving a shared-device token removes pending deliveries for its former user.
select lives_ok($$ select public.register_device_token(
  'owner-fcm-token-000000000001','android') $$,
  'Owner refreshes token before reassignment test');
set local "request.jwt.claims" to
  '{"sub":"a0000000-0000-0000-0000-000000000003","role":"authenticated"}';
select lives_ok($$ select public.register_device_token(
  'owner-fcm-token-000000000001','android') $$,
  'Token can move to the current account');
set local role postgres;
select is((select t.user_id from public.device_tokens as t
  where t.token='owner-fcm-token-000000000001'),
  'a0000000-0000-0000-0000-000000000003'::uuid,
  'Reassigned token belongs only to the current account');
select is((select count(*)::integer from public.notification_deliveries as d
  join public.notifications as n
    on (n.id,n.user_id)=(d.notification_id,d.user_id)
  join public.device_tokens as t
    on (t.id,t.user_id)=(d.device_token_id,d.user_id)
  where t.token='owner-fcm-token-000000000001'),0,
  'Reassignment removes former-owner deliveries');

create temp table claimed_delivery on commit drop as
select null::uuid as delivery_id limit 0;
grant select,insert on claimed_delivery to service_role;
set local role service_role;
insert into claimed_delivery(delivery_id)
select d.delivery_id from public.claim_push_deliveries(1) as d;
select is((select count(*)::integer from claimed_delivery),1,
  'Service role claims one available delivery');
select lives_ok($$ select public.complete_push_delivery(
  (select c.delivery_id from claimed_delivery as c),'sent') $$,
  'Service role can mark a claimed delivery sent');
select throws_ok($$ select public.complete_push_delivery(
  'ffffffff-ffff-ffff-ffff-ffffffffffff','sent') $$,
  null,'delivery_not_found','Unknown delivery is rejected');

set local role postgres;
select is((select d.status from public.notification_deliveries as d
  where d.id=(select c.delivery_id from claimed_delivery as c)),
  'sent','Completed delivery is terminal');

select * from finish();
rollback;
