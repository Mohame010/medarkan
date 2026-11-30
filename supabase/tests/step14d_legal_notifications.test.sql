-- pgTAP coverage for Step 14d legal notification fan-out and outbox behavior.
begin;
select * from no_plan();

select ok(c.relrowsecurity,'RLS enabled on legal daily usage') from pg_catalog.pg_class c
join pg_catalog.pg_namespace n on n.oid=c.relnamespace
where n.nspname='public' and c.relname='legal_notification_daily_usage';
select ok(not has_table_privilege('anon','public.legal_notification_daily_usage','select,insert,update,delete'),'Anon has no legal usage access');
select ok(not has_table_privilege('authenticated','public.legal_notification_daily_usage','select,insert,update,delete'),'Clients have no legal usage access');
select ok(exists(select 1 from information_schema.columns where table_schema='public'
 and table_name='notification_preferences' and column_name='legal_requests_push'),'Legal request preference exists');
select ok(exists(select 1 from information_schema.columns where table_schema='public'
 and table_name='notification_preferences' and column_name='legal_updates_push'),'Legal update preference exists');
select like((select pg_get_constraintdef(oid) from pg_catalog.pg_constraint
 where conname='notifications_event_type_check'),'%legal_review_received%','Legal events are allowed');
select ok(not exists(select 1 from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid=p.pronamespace,
 lateral pg_catalog.aclexplode(coalesce(p.proacl,pg_catalog.acldefault('f',p.proowner))) a
 where n.nspname in ('public','private') and p.proname in (
  'fanout_legal_request_new','enqueue_notification','notify_legal_matched_cancellation',
  'notify_consultant_verification_decided','claim_push_deliveries',
  'cleanup_old_notifications','publish_legal_request','submit_legal_proposal',
  'choose_legal_proposal','cancel_legal_request','submit_legal_review','expire_legal_requests')
 and a.grantee=0 and a.privilege_type='EXECUTE'),'PUBLIC executes no Step 14d function');
select ok(not has_function_privilege('anon','public.update_my_notification_preferences(boolean,boolean,boolean,boolean,boolean,boolean,boolean)','execute'),'Anon cannot update legal preferences');
select ok(not has_function_privilege('authenticated','public.claim_push_deliveries(integer)','execute'),'Clients cannot claim the outbox');
select ok(has_function_privilege('service_role','public.claim_push_deliveries(integer)','execute'),'Service worker retains claim access');

insert into auth.users(id,email) values
 ('14d00000-0000-4000-8000-000000000001','14d-owner@example.com'),
 ('14d00000-0000-4000-8000-000000000002','14d-admin@example.com')
on conflict(id) do nothing;
insert into public.governorates(id,name_ar,name_en,is_active) overriding system value
values(1494,'محافظة اختبار 14د','Step 14D Governorate',true)
on conflict(id) do update set is_active=true;
insert into public.bar_branches(id,name_ar,name_en,is_active) overriding system value
values(1494,'نقابة اختبار 14د','Step 14D Bar',true)
on conflict(id) do update set is_active=true;
update public.profiles set full_name='مالك إشعارات قانونية',governorate_id=1494
where id='14d00000-0000-4000-8000-000000000001';
insert into public.user_roles(user_id,role)
values('14d00000-0000-4000-8000-000000000001','pharmacy_owner') on conflict do nothing;
insert into public.admin_users(user_id) values('14d00000-0000-4000-8000-000000000002') on conflict do nothing;

create temp table s14d_named(user_id uuid primary key,kind text unique,request_id uuid);
insert into s14d_named(user_id,kind,request_id) values
 (extensions.gen_random_uuid(),'eligible_ar',extensions.gen_random_uuid()),
 (extensions.gen_random_uuid(),'eligible_en',extensions.gen_random_uuid()),
 (extensions.gen_random_uuid(),'wrong_specialty',extensions.gen_random_uuid()),
 (extensions.gen_random_uuid(),'expired',extensions.gen_random_uuid()),
 (extensions.gen_random_uuid(),'unlisted',extensions.gen_random_uuid()),
 (extensions.gen_random_uuid(),'suspended',extensions.gen_random_uuid()),
 (extensions.gen_random_uuid(),'preference_off',extensions.gen_random_uuid());
insert into auth.users(id,email)
select user_id,'14d-'||kind||'@example.com' from s14d_named;
update public.profiles p set full_name='مستشار '||n.kind,governorate_id=1494,
 preferred_locale=case when n.kind='eligible_en' then 'en' else 'ar' end
from s14d_named n where p.id=n.user_id;
insert into public.user_roles(user_id,role) select user_id,'legal_consultant' from s14d_named;
insert into public.consultant_profiles(user_id,bar_registration_number,bar_branch_id,bar_grade,
 bar_first_registration_year,bio,hourly_rate_piasters,first_verified_at,is_listed,is_suspended)
select user_id,'BAR-14D-'||kind,1494,'primary_courts',2015,'',20000,now(),
 kind<>'unlisted',kind='suspended' from s14d_named;
insert into public.consultant_specialties(user_id,specialty_code)
select user_id,case when kind='wrong_specialty' then 'employment_labor'
 else 'pharmacy_licensing_regulation' end from s14d_named;
insert into public.consultant_verification_requests(id,user_id,status,request_purpose,
 bar_registration_number,bar_branch_id,bar_grade,bar_first_registration_year,proof_year,
 upload_batch_id,challenge_code,challenge_expires_at,consented_at,submitted_at,
 submitted_full_name,reviewed_by,reviewed_at)
select request_id,user_id,'approved','new','BAR-14D-'||kind,1494,'primary_courts',2015,
 extract(year from (now() at time zone 'Africa/Cairo'))::smallint,extensions.gen_random_uuid(),
 'ABC14D',now(),now(),now(),'مستشار اختبار','14d00000-0000-4000-8000-000000000002',now()
from s14d_named;
insert into public.consultant_credentials(user_id,bar_registration_number,bar_branch_id,proof_year,
 expires_on,verified_at,first_verified_at,verified_by,request_id)
select user_id,'BAR-14D-'||kind,1494,
 case when kind='expired' then extract(year from (now() at time zone 'Africa/Cairo'))::smallint-1
 else extract(year from (now() at time zone 'Africa/Cairo'))::smallint end,
 case when kind='expired' then make_date(extract(year from (now() at time zone 'Africa/Cairo'))::integer-1,12,31)
 else make_date(extract(year from (now() at time zone 'Africa/Cairo'))::integer,12,31) end,
 now(),now(),'14d00000-0000-4000-8000-000000000002',request_id from s14d_named;
insert into public.device_tokens(user_id,token,platform)
select user_id,'step14d-device-token-'||kind,'android' from s14d_named;
insert into public.notification_preferences(user_id,push_enabled,legal_requests_push)
select user_id,true,false from s14d_named where kind='preference_off';

insert into public.legal_requests(id,owner_id,category,urgency,title,description,governorate_id,
 status,upload_batch_id,owner_contact_phone,published_at,expires_at)
values('14d10000-0000-4000-8000-000000000001','14d00000-0000-4000-8000-000000000001',
 'pharmacy_licensing_regulation','urgent','Urgent legal request',
 'A sufficiently long description that is never copied into a notification.',1494,'open',
 '14d11000-0000-4000-8000-000000000001','+201000001410',now(),now()+interval '7 days');
select is(private.fanout_legal_request_new('14d10000-0000-4000-8000-000000000001'),2,'Only eligible matching consultants receive public fan-out');
select is((select count(*)::integer from public.notifications n where n.entity_id='14d10000-0000-4000-8000-000000000001' and n.event_type='legal_request_new'),2,'Every selected recipient gets one inbox row');
select is((select count(*)::integer from public.notification_deliveries d join public.notifications n on n.id=d.notification_id where n.entity_id='14d10000-0000-4000-8000-000000000001'),2,'Eligible recipients receive outbox rows');
select is((select count(*)::integer from public.notifications n join s14d_named x on x.user_id=n.user_id
 where n.entity_id='14d10000-0000-4000-8000-000000000001' and x.kind in ('wrong_specialty','expired','unlisted','suspended','preference_off')),0,'Specialty, expiry, listing, suspension, and preference exclusions all apply');
select is((select count(*)::integer from public.notifications where entity_id='14d10000-0000-4000-8000-000000000001' and render_variant='urgent'),2,'Urgent requests carry only a private render variant');
select is(private.fanout_legal_request_new('14d10000-0000-4000-8000-000000000001'),0,'Fan-out is idempotent per request and recipient');

create temp table s14d_cap(user_id uuid primary key,n integer,request_id uuid);
insert into s14d_cap select extensions.gen_random_uuid(),n,extensions.gen_random_uuid() from generate_series(1,101) n;
insert into auth.users(id,email) select user_id,'14d-cap-'||n||'@example.com' from s14d_cap;
update public.profiles p set full_name='Cap Consultant '||c.n,governorate_id=1494 from s14d_cap c where p.id=c.user_id;
insert into public.user_roles(user_id,role) select user_id,'legal_consultant' from s14d_cap;
insert into public.consultant_profiles(user_id,bar_registration_number,bar_branch_id,bar_grade,
 bar_first_registration_year,bio,hourly_rate_piasters,first_verified_at,is_listed)
select user_id,'CAP-14D-'||n,1494,'primary_courts',2015,'',20000,now(),true from s14d_cap;
insert into public.consultant_specialties(user_id,specialty_code) select user_id,'tax_insurance' from s14d_cap;
insert into public.consultant_verification_requests(id,user_id,status,request_purpose,
 bar_registration_number,bar_branch_id,bar_grade,bar_first_registration_year,proof_year,
 upload_batch_id,challenge_code,challenge_expires_at,consented_at,submitted_at,
 submitted_full_name,reviewed_by,reviewed_at)
select request_id,user_id,'approved','new','CAP-14D-'||n,1494,'primary_courts',2015,
 extract(year from (now() at time zone 'Africa/Cairo'))::smallint,extensions.gen_random_uuid(),
 'CAP14D',now(),now(),now(),'Cap Consultant','14d00000-0000-4000-8000-000000000002',now() from s14d_cap;
insert into public.consultant_credentials(user_id,bar_registration_number,bar_branch_id,proof_year,
 expires_on,verified_at,first_verified_at,verified_by,request_id)
select user_id,'CAP-14D-'||n,1494,extract(year from (now() at time zone 'Africa/Cairo'))::smallint,
 make_date(extract(year from (now() at time zone 'Africa/Cairo'))::integer,12,31),now(),now(),
 '14d00000-0000-4000-8000-000000000002',request_id from s14d_cap;
insert into public.device_tokens(user_id,token,platform)
select user_id,'step14d-cap-device-token-'||n,'android' from s14d_cap;
insert into public.notifications(user_id,event_type,entity_id,event_key,data,created_at)
select user_id,'legal_request_new',extensions.gen_random_uuid(),'s14d-prior-'||n,
 jsonb_build_object('request_id',extensions.gen_random_uuid()::text),now()
from s14d_cap where n=101;
insert into public.legal_notification_daily_usage(user_id,usage_date,push_count)
select user_id,(now() at time zone 'Africa/Cairo')::date,5 from s14d_cap where n=1;
insert into public.legal_requests(id,owner_id,category,urgency,title,description,governorate_id,
 status,upload_batch_id,owner_contact_phone,published_at,expires_at)
values('14d10000-0000-4000-8000-000000000002','14d00000-0000-4000-8000-000000000001',
 'tax_insurance','normal','Tax legal request','A sufficiently long tax and insurance consultation description.',1494,
 'open','14d11000-0000-4000-8000-000000000002','+201000001410',now(),now()+interval '7 days');
select is(private.fanout_legal_request_new('14d10000-0000-4000-8000-000000000002'),100,'Public request fan-out is capped at 100');
select is((select count(*)::integer from public.notifications where entity_id='14d10000-0000-4000-8000-000000000002'),100,'Recipient cap limits inbox fan-out');
select is((select count(*)::integer from public.notifications n join s14d_cap c on c.user_id=n.user_id
 where n.entity_id='14d10000-0000-4000-8000-000000000002' and c.n=101),0,'Least recently notified ordering excludes the most recent recipient');
select is((select count(*)::integer from public.notification_deliveries d join public.notifications n on n.id=d.notification_id
 where n.entity_id='14d10000-0000-4000-8000-000000000002'),99,'Five-per-day cap suppresses only the capped recipient push');
select is((select push_count from public.legal_notification_daily_usage u join s14d_cap c on c.user_id=u.user_id where c.n=1),5,'Daily usage never exceeds five');

-- Direct inquiry always has an inbox row, while its category preference controls push.
select private.enqueue_notification((select user_id from s14d_named where kind='preference_off'),
 'legal_direct_inquiry','14d10000-0000-4000-8000-000000000001','s14d-direct-disabled',
 jsonb_build_object('request_id','14d10000-0000-4000-8000-000000000001'));
select is((select count(*)::integer from public.notifications where event_key='s14d-direct-disabled'),1,'Disabled direct inquiry still creates inbox');
select is((select count(*)::integer from public.notification_deliveries d join public.notifications n on n.id=d.notification_id where n.event_key='s14d-direct-disabled'),0,'Disabled direct inquiry creates no push');

-- Every proposal gets an inbox row; at most one push per request per two minutes.
select private.enqueue_notification('14d00000-0000-4000-8000-000000000001','legal_proposal_received',
 '14d10000-0000-4000-8000-000000000001','s14d-proposal-1',jsonb_build_object('request_id','14d10000-0000-4000-8000-000000000001'));
select private.enqueue_notification('14d00000-0000-4000-8000-000000000001','legal_proposal_received',
 '14d10000-0000-4000-8000-000000000001','s14d-proposal-2',jsonb_build_object('request_id','14d10000-0000-4000-8000-000000000001'));
select is((select count(*)::integer from public.notifications where event_key in ('s14d-proposal-1','s14d-proposal-2')),2,'Every proposal produces an inbox row');
select is((select count(*)::integer from public.notification_deliveries d join public.notifications n on n.id=d.notification_id where n.event_key in ('s14d-proposal-1','s14d-proposal-2')),0,'No owner token means no proposal push while inbox remains');

insert into public.device_tokens(user_id,token,platform)
values('14d00000-0000-4000-8000-000000000001','step14d-owner-device-token','android');
select private.enqueue_notification('14d00000-0000-4000-8000-000000000001','legal_proposal_received',
 '14d10000-0000-4000-8000-000000000002','s14d-proposal-3',jsonb_build_object('request_id','14d10000-0000-4000-8000-000000000002'));
select private.enqueue_notification('14d00000-0000-4000-8000-000000000001','legal_proposal_received',
 '14d10000-0000-4000-8000-000000000002','s14d-proposal-4',jsonb_build_object('request_id','14d10000-0000-4000-8000-000000000002'));
select is((select count(*)::integer from public.notification_deliveries d join public.notifications n on n.id=d.notification_id where n.event_key in ('s14d-proposal-3','s14d-proposal-4')),1,'Proposal pushes are throttled to one per request per two minutes');

select private.enqueue_notification((select user_id from s14d_named where kind='eligible_ar'),
 'legal_proposal_not_chosen','14d10000-0000-4000-8000-000000000001','s14d-not-chosen',
 jsonb_build_object('request_id','14d10000-0000-4000-8000-000000000001'));
select is((select count(*)::integer from public.notification_deliveries d join public.notifications n on n.id=d.notification_id where n.event_key='s14d-not-chosen'),0,'Not-chosen event is inbox-only');

select private.enqueue_notification((select user_id from s14d_named where kind='eligible_ar'),
 'legal_proposal_chosen','14d10000-0000-4000-8000-000000000001','s14d-chosen',
 jsonb_build_object('request_id','14d10000-0000-4000-8000-000000000001'));
select private.enqueue_notification((select user_id from s14d_named where kind='eligible_ar'),
 'legal_request_cancelled','14d10000-0000-4000-8000-000000000001','s14d-cancelled',
 jsonb_build_object('request_id','14d10000-0000-4000-8000-000000000001'));
select private.enqueue_notification('14d00000-0000-4000-8000-000000000001',
 'legal_request_expired','14d10000-0000-4000-8000-000000000001','s14d-expired',
 jsonb_build_object('request_id','14d10000-0000-4000-8000-000000000001'));
select is((select count(*)::integer from public.notifications where event_key in
 ('s14d-chosen','s14d-cancelled','s14d-expired')),3,'Chosen, cancelled, and expired events create inbox rows');

insert into public.consultant_verification_audit(request_id,actor_id,action)
select request_id,'14d00000-0000-4000-8000-000000000002','approved'
from s14d_named where kind='eligible_ar';
select is((select count(*)::integer from public.notifications n join s14d_named x on x.request_id=n.entity_id
 where x.kind='eligible_ar' and n.event_type='consultant_verification_decided'),1,'Consultant verification decision uses the normal notification pipeline');

set local role authenticated;
select set_config('request.jwt.claims',(select jsonb_build_object(
 'sub',user_id,'role','authenticated')::text from s14d_named where kind='eligible_en'),true);
select public.update_my_notification_preferences(true,true,true,true,true,false,false);
select is((select legal_requests_push from public.get_my_notification_preferences()),false,'Seven-argument preference RPC updates legal requests');
select is((select legal_updates_push from public.get_my_notification_preferences()),false,'Seven-argument preference RPC updates legal updates');
select public.update_my_notification_preferences(true,true,true,true,true);
select is((select legal_requests_push from public.get_my_notification_preferences()),false,'Legacy preference RPC preserves legal request setting');
set local role postgres;

savepoint s14d_outbox;
select private.enqueue_notification((select user_id from s14d_named where kind='eligible_en'),
 'legal_review_received','14d10000-0000-4000-8000-000000000001','s14d-transactional',
 jsonb_build_object('request_id','14d10000-0000-4000-8000-000000000001'));
select is((select count(*)::integer from public.notifications where event_key='s14d-transactional'),1,'Inbox row exists inside source transaction');
select is((select count(*)::integer from public.notification_deliveries d join public.notifications n on n.id=d.notification_id where n.event_key='s14d-transactional'),1,'Outbox row exists inside source transaction');
rollback to savepoint s14d_outbox;
select is((select count(*)::integer from public.notifications where event_key='s14d-transactional'),0,'Rolling back source transaction removes inbox and outbox');

select like(pg_get_functiondef('public.publish_legal_request(uuid)'::regprocedure),'%fanout_legal_request_new%','Publish hook uses legal fan-out');
select like(pg_get_functiondef('public.submit_legal_proposal(uuid,text,boolean,text)'::regprocedure),'%legal_proposal_received%','Proposal hook is installed');
select like(pg_get_functiondef('public.choose_legal_proposal(uuid)'::regprocedure),'%legal_proposal_not_chosen%','Selection hook is installed');
select like(pg_get_functiondef('private.expire_legal_requests(integer)'::regprocedure),'%legal_request_expired%','Expiry hook is installed');
select like(pg_get_functiondef('public.submit_legal_review(uuid,integer,text)'::regprocedure),'%legal_review_received%','Review hook is installed');
select like(pg_get_functiondef('private.notify_consultant_verification_decided()'::regprocedure),'%enqueue_notification%','Consultant verification uses normal outbox');

select is((select count(*)::integer from jsonb_object_keys((select data from public.notifications where event_key='s14d-proposal-3'))),1,'Legal notification data has one key');
select ok((select data ? 'request_id' from public.notifications where event_key='s14d-proposal-3'),'Legal notification payload key is request_id');
select like(pg_get_functiondef('private.notify_application_inserted()'::regprocedure),'%new_application%','Existing application event remains');
select like(pg_get_functiondef('private.notify_urgent_request_status()'::regprocedure),'%urgent_request_new%','Existing urgent event remains');
select like(pg_get_functiondef('private.notify_practitioner_verification_decided()'::regprocedure),'%enqueue_notification%','Existing verification event remains');

select * from finish();
rollback;
