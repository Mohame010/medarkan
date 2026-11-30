-- pgTAP tests for Step 9a plans, subscriptions, and applications.
-- Execution: supabase test db

begin;
select * from no_plan();

select ok(to_regprocedure('public.apply_to_job(uuid,boolean,text)') is null,
  'Legacy apply RPC cannot omit screening answers');
select ok(has_function_privilege('authenticated',
  'public.apply_to_job(uuid,boolean,text,jsonb)','execute'),
  'Authenticated applicants can submit screening answers');
select ok(not has_function_privilege('authenticated',
  'private.apply_to_job(uuid,boolean,text)','execute'),
  'Legacy private apply function is not client executable');
select like(pg_get_function_result(
  'public.owner_list_applications(uuid,text,integer,timestamptz,uuid)'::regprocedure
), '%answers jsonb%', 'Owners receive consented screening answers');

insert into auth.users (id, email, phone) values
  ('90000000-0000-0000-0000-000000000001','s9-owner@example.com','+201001111111'),
  ('90000000-0000-0000-0000-000000000002','s9-other-owner@example.com','+201002222222'),
  ('90000000-0000-0000-0000-000000000003','s9-applicant@example.com','+201003333333'),
  ('90000000-0000-0000-0000-000000000004','s9-intern@example.com',null),
  ('90000000-0000-0000-0000-000000000005','s9-expired@example.com','+201005555555'),
  ('90000000-0000-0000-0000-000000000006','s9-unverified@example.com','+201006666666'),
  ('90000000-0000-0000-0000-000000000007','s9-missing-profile@example.com','+201007777777')
on conflict (id) do nothing;

delete from public.profiles as p
where p.id = '90000000-0000-0000-0000-000000000007';

insert into public.user_roles (user_id, role) values
  ('90000000-0000-0000-0000-000000000001','pharmacy_owner'),
  ('90000000-0000-0000-0000-000000000002','pharmacy_owner'),
  ('90000000-0000-0000-0000-000000000003','pharmacist'),
  ('90000000-0000-0000-0000-000000000004','intern'),
  ('90000000-0000-0000-0000-000000000005','pharmacist'),
  ('90000000-0000-0000-0000-000000000006','pharmacist')
on conflict do nothing;

insert into public.governorates (id,name_ar,name_en,is_active)
overriding system value values
  (991,'محافظة تطبيقات','Applications Governorate',true),
  (992,'محافظة أخرى','Other Governorate',true)
on conflict (id) do update set is_active=true;
insert into public.universities (id,name_ar,name_en,governorate_id,is_active)
overriding system value values
  (991,'جامعة تطبيقات','Applications University',991,true)
on conflict (id) do update set is_active=true;

update public.profiles as p set
  full_name = case p.id
    when '90000000-0000-0000-0000-000000000003' then 'أحمد محمد محمود'
    when '90000000-0000-0000-0000-000000000004' then 'منى أحمد محمود'
    else coalesce(p.full_name,'مستخدم اختبار تطبيقات') end,
  governorate_id = 991
where p.id between '90000000-0000-0000-0000-000000000001'
  and '90000000-0000-0000-0000-000000000006';

insert into public.practitioner_details(user_id,university_id,graduation_year)
values
 ('90000000-0000-0000-0000-000000000003',991,2024),
 ('90000000-0000-0000-0000-000000000004',991,2027),
 ('90000000-0000-0000-0000-000000000005',991,2020),
 ('90000000-0000-0000-0000-000000000006',991,2026)
on conflict (user_id) do nothing;

insert into public.pharmacies(
 id,owner_id,name,license_holder_name,manager_name,license_number,
 governorate_id,address,status,location
) values
 ('91000000-0000-0000-0000-000000000001','90000000-0000-0000-0000-000000000001',
  'صيدلية تطبيقات','أحمد محمد علي','محمود حسن علي','S9-MAIN',991,
  'عنوان صيدلية تطبيقات طويل','verified',
  extensions.st_setsrid(extensions.st_makepoint(31.2,30.0),4326)::extensions.geography),
 ('91000000-0000-0000-0000-000000000002','90000000-0000-0000-0000-000000000002',
  'صيدلية أخرى','أحمد محمد علي','محمود حسن علي','S9-OTHER',992,
  'عنوان صيدلية أخرى طويل','verified',
  extensions.st_setsrid(extensions.st_makepoint(31.3,30.1),4326)::extensions.geography),
 ('91000000-0000-0000-0000-000000000003','90000000-0000-0000-0000-000000000001',
  'صيدلية غير موثقة','أحمد محمد علي','محمود حسن علي','S9-HIDDEN',991,
  'عنوان صيدلية غير موثقة طويل','unverified',null),
 ('91000000-0000-0000-0000-000000000004','90000000-0000-0000-0000-000000000001',
  'صيدلية بلا موقع','أحمد محمد علي','محمود حسن علي','S9-NOLOC',991,
  'عنوان صيدلية بلا موقع طويل','verified',null);

insert into public.jobs(
 id,pharmacy_id,owner_id,title,description,target_role,employment_type,
 governorate_id,status,expires_at,created_at
) values
 ('92000000-0000-0000-0000-000000000001','91000000-0000-0000-0000-000000000001','90000000-0000-0000-0000-000000000001','Pharmacist application job','A valid pharmacist application job description','pharmacist','full_time',991,'open',now()+interval '7 days',now()-interval '10 minutes'),
 ('92000000-0000-0000-0000-000000000002','91000000-0000-0000-0000-000000000001','90000000-0000-0000-0000-000000000001','Intern application job','A valid intern application job description','intern','full_time',991,'open',now()+interval '7 days',now()-interval '9 minutes'),
 ('92000000-0000-0000-0000-000000000003','91000000-0000-0000-0000-000000000001','90000000-0000-0000-0000-000000000001','Both application job','A valid both role application job description','both','part_time',991,'open',now()+interval '7 days',now()-interval '8 minutes'),
 ('92000000-0000-0000-0000-000000000004','91000000-0000-0000-0000-000000000001','90000000-0000-0000-0000-000000000001','Closed application job','A valid closed application job description','pharmacist','full_time',991,'closed',now()+interval '7 days',now()-interval '7 minutes'),
 ('92000000-0000-0000-0000-000000000005','91000000-0000-0000-0000-000000000001','90000000-0000-0000-0000-000000000001','Expired application job','A valid expired application job description','pharmacist','full_time',991,'open',now()-interval '1 minute',now()-interval '6 minutes'),
 ('92000000-0000-0000-0000-000000000006','91000000-0000-0000-0000-000000000003','90000000-0000-0000-0000-000000000001','Unverified pharmacy job','A valid hidden pharmacy job description','pharmacist','full_time',991,'open',now()+interval '7 days',now()-interval '5 minutes'),
 ('92000000-0000-0000-0000-000000000007','91000000-0000-0000-0000-000000000004','90000000-0000-0000-0000-000000000001','No location pharmacy job','A valid no location job description','pharmacist','full_time',991,'open',now()+interval '7 days',now()-interval '4 minutes'),
 ('92000000-0000-0000-0000-000000000008','91000000-0000-0000-0000-000000000002','90000000-0000-0000-0000-000000000002','Other owner job','A valid other owner application job','pharmacist','shift',992,'open',now()+interval '7 days',now()-interval '3 minutes');

insert into public.jobs(
 id,pharmacy_id,owner_id,title,description,target_role,employment_type,
 governorate_id,status,expires_at,created_at
)
select ('92000000-0000-0000-0000-0000000001'||lpad(n::text,2,'0'))::uuid,
 '91000000-0000-0000-0000-000000000001',
 '90000000-0000-0000-0000-000000000001','Quota test job '||n,
 'A valid quota application fixture description','pharmacist','full_time',991,
 'open',now()+interval '7 days',now()-pg_catalog.make_interval(mins => n)
from generate_series(1,30) as n;

insert into public.verification_requests(
 id,user_id,kind,document_type,status,registration_number,branch_id,
 claimed_expiry_date,upload_batch_id,challenge_code,challenge_expires_at,
 consented_at,submitted_at,submitted_full_name
) values
 ('93000000-0000-0000-0000-000000000003','90000000-0000-0000-0000-000000000003','pharmacist','syndicate_card','approved','S9-3',1,(now() at time zone 'Africa/Cairo')::date+365,'94000000-0000-0000-0000-000000000003','ABC234',now()+interval '1 day',now(),now(),'أحمد محمد محمود'),
 ('93000000-0000-0000-0000-000000000004','90000000-0000-0000-0000-000000000004','intern','intern_card','approved',null,null,(now() at time zone 'Africa/Cairo')::date+365,'94000000-0000-0000-0000-000000000004','ABC235',now()+interval '1 day',now(),now(),'منى أحمد محمود'),
 ('93000000-0000-0000-0000-000000000005','90000000-0000-0000-0000-000000000005','pharmacist','syndicate_card','approved','S9-5',1,(now() at time zone 'Africa/Cairo')::date-1,'94000000-0000-0000-0000-000000000005','ABC236',now()+interval '1 day',now(),now(),'محمد أحمد محمود');

insert into public.verified_credentials(
 user_id,kind,registration_number,branch_id,expires_on,verified_at,verified_by,request_id
) values
 ('90000000-0000-0000-0000-000000000003','pharmacist','S9-3',1,(now() at time zone 'Africa/Cairo')::date+365,now(),'90000000-0000-0000-0000-000000000001','93000000-0000-0000-0000-000000000003'),
 ('90000000-0000-0000-0000-000000000004','intern',null,null,(now() at time zone 'Africa/Cairo')::date+365,now(),'90000000-0000-0000-0000-000000000001','93000000-0000-0000-0000-000000000004'),
 ('90000000-0000-0000-0000-000000000005','pharmacist','S9-5',1,(now() at time zone 'Africa/Cairo')::date-1,now(),'90000000-0000-0000-0000-000000000001','93000000-0000-0000-0000-000000000005');

-- Exact privilege boundaries.
select results_eq(
  $$ select count(*)::integer from information_schema.routine_privileges rp
     where rp.grantee in ('PUBLIC','anon')
       and rp.routine_schema in ('public','private')
       and rp.routine_name in ('application_quota_constants','grant_subscription',
         'get_my_entitlements','apply_to_job','withdraw_application',
         'my_applications','my_applications_for_jobs',
         'owner_list_applications','owner_set_application_status') $$,
  $$ values(0) $$,'PUBLIC and anon have no Step 9a execute grants');
select ok(not has_function_privilege('authenticated',
  'private.application_quota_constants()','EXECUTE'),
  'Authenticated cannot execute quota constants directly');
select ok(not has_function_privilege('authenticated',
  'private.grant_subscription(uuid,text,timestamp with time zone)','EXECUTE'),
  'Authenticated cannot grant subscriptions');
select ok(has_function_privilege('service_role',
  'private.grant_subscription(uuid,text,timestamp with time zone)','EXECUTE'),
  'Service role can grant subscriptions');
select results_eq(
  $$ select count(*)::integer from pg_catalog.pg_proc p
     join pg_catalog.pg_namespace n on n.oid=p.pronamespace
     where n.nspname='public'
       and p.proname in ('get_my_entitlements','apply_to_job','withdraw_application',
         'my_applications','my_applications_for_jobs',
         'owner_list_applications','owner_set_application_status')
       and p.prosecdef $$,
  $$ values(0) $$,'All public Step 9a wrappers are security invoker');
select results_eq(
  $$ select count(*)::integer from pg_catalog.pg_proc p
     join pg_catalog.pg_namespace n on n.oid=p.pronamespace
     where n.nspname='private'
       and p.proname in ('application_quota_constants','grant_subscription',
         'get_my_entitlements','apply_to_job','withdraw_application',
         'my_applications','my_applications_for_jobs',
         'owner_list_applications','owner_set_application_status')
       and not p.prosecdef $$,
  $$ values(0) $$,'All private Step 9a functions are security definer');
select results_eq(
  $$ select count(*)::integer from pg_catalog.pg_proc p
     join pg_catalog.pg_namespace n on n.oid=p.pronamespace
     where n.nspname in ('public','private')
       and p.proname in ('application_quota_constants','grant_subscription',
         'get_my_entitlements','apply_to_job','withdraw_application',
         'my_applications','my_applications_for_jobs',
         'owner_list_applications','owner_set_application_status')
       and not (p.proconfig @> array['search_path=']) $$,
  $$ values(0) $$,'Every Step 9a function has an empty search path');

set local role anon;
select throws_ok($$ select * from public.plans $$,'42501',null,
  'Anon cannot read plans');
select throws_ok($$ select * from public.subscriptions $$,'42501',null,
  'Anon cannot read subscriptions');
select throws_ok($$ select * from public.applications $$,'42501',null,
  'Anon cannot read applications');
select throws_ok($$ select * from public.my_applications_for_jobs(
  array['92000000-0000-0000-0000-000000000003'::uuid]) $$,
  '42501',null,'Anon cannot query application states for jobs');

set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000003","role":"authenticated"}';
select is((select count(*)::integer from public.plans),2,
  'Authenticated users see active plans');
set local role postgres;
update public.plans as p set is_active=false where p.code='pro_month';
set local role authenticated;
select is((select count(*)::integer from public.plans),1,
  'Inactive plans are hidden');
select throws_ok($$ insert into public.plans(code,audience,name_ar,name_en,
 applications_included,duration_days,price_piasters) values(
 'forbidden','practitioner','ممنوع','Forbidden',1,1,0) $$,'42501',null,
 'Clients cannot write plans');
select throws_ok($$ select * from public.applications $$,'42501',null,
  'Applicants cannot directly read applications');
select throws_ok($$ insert into public.applications(
 job_id,applicant_id,pharmacy_id,owner_id,quota_source,
 applicant_snapshot,job_snapshot,consented_at) values(
 '92000000-0000-0000-0000-000000000001',(select auth.uid()),
 '91000000-0000-0000-0000-000000000001',
 '90000000-0000-0000-0000-000000000001','free','{}','{}',now()) $$,
 '42501',null,'Clients cannot insert applications');

-- Validation codes and their documented precedence.
set local "request.jwt.claims" to '{"role":"authenticated"}';
select throws_ok($$ select public.apply_to_job(null,false,null) $$,
  null,'unauthorized','Unauthorized is first');
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000007","role":"authenticated"}';
select throws_ok($$ select public.apply_to_job(null,false,null) $$,
  null,'profile_missing','Profile missing precedes consent');
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000006","role":"authenticated"}';
select throws_ok($$ select public.apply_to_job(null,false,null) $$,
  null,'consent_required','Consent precedes credential and job checks');
select throws_ok($$ select public.apply_to_job(null,true,null) $$,
  null,'not_verified','Missing credential precedes job checks');
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000005","role":"authenticated"}';
select throws_ok($$ select public.apply_to_job(null,true,null) $$,
  null,'credential_expired','Expired credential precedes job checks');
select is((select e.can_apply from public.get_my_entitlements() as e),false,
  'Expired credential makes entitlement can_apply false');
select is((select e.credential_kind from public.get_my_entitlements() as e),
  'pharmacist','Entitlements still report the expired credential kind');
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000003","role":"authenticated"}';
select throws_ok($$ select public.apply_to_job(
 'ffffffff-ffff-ffff-ffff-ffffffffffff',true,null) $$,
 null,'job_not_found','Unknown jobs are hidden');
select throws_ok($$ select public.apply_to_job(
 '92000000-0000-0000-0000-000000000004',true,null) $$,
 null,'job_not_found','Closed jobs are hidden');
select throws_ok($$ select public.apply_to_job(
 '92000000-0000-0000-0000-000000000005',true,null) $$,
 null,'job_not_found','Expired jobs are hidden');
select throws_ok($$ select public.apply_to_job(
 '92000000-0000-0000-0000-000000000006',true,null) $$,
 null,'job_not_found','Jobs at unverified pharmacies are hidden');
select throws_ok($$ select public.apply_to_job(
 '92000000-0000-0000-0000-000000000007',true,null) $$,
 null,'job_not_found','Jobs at pharmacies without location are hidden');
select throws_ok($$ select public.apply_to_job(
 '92000000-0000-0000-0000-000000000002',true,null) $$,
 null,'role_mismatch','Credential kind must match target role');

set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000001","role":"authenticated"}';
set local role postgres;
insert into public.verification_requests(
 id,user_id,kind,document_type,status,registration_number,branch_id,
 claimed_expiry_date,upload_batch_id,challenge_code,challenge_expires_at,
 consented_at
) values('93000000-0000-0000-0000-000000000001',
 '90000000-0000-0000-0000-000000000001','pharmacist','syndicate_card',
 'approved','S9-1',1,(now() at time zone 'Africa/Cairo')::date+365,
 '94000000-0000-0000-0000-000000000001','ABC237',now()+interval '1 day',now());
insert into public.verified_credentials(
 user_id,kind,registration_number,branch_id,expires_on,verified_at,verified_by,request_id
) values('90000000-0000-0000-0000-000000000001','pharmacist','S9-1',1,
 (now() at time zone 'Africa/Cairo')::date+365,now(),'90000000-0000-0000-0000-000000000002',
 '93000000-0000-0000-0000-000000000001');
set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000001","role":"authenticated"}';
select throws_ok($$ select public.apply_to_job(
 '92000000-0000-0000-0000-000000000001',true,null) $$,
 null,'cannot_apply_own','Owners cannot apply to their own pharmacy job');

-- Role both, fallback phone normalization, snapshot, duplicate, and withdrawal.
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000004","role":"authenticated"}';
select throws_ok($$ select public.apply_to_job(
 '92000000-0000-0000-0000-000000000003',true,null) $$,
 null,'contact_phone_required','Missing auth phone requires a supplied phone');
select throws_ok($$ select public.apply_to_job(
 '92000000-0000-0000-0000-000000000003',true,'123') $$,
 null,'invalid_phone','Invalid fallback phone is rejected');
create temp table s9_intern_application on commit drop as
select public.apply_to_job(
 '92000000-0000-0000-0000-000000000003',true,'٠٠٢٠ ١٠ ١٢٣٤ ٥٦٧٨'
) as application_id;
set local role postgres;
select is((select a.applicant_snapshot->>'contact_phone'
 from public.applications as a
 where a.id=(select i.application_id from s9_intern_application as i)),
 '+201012345678','Arabic-Indic 0020 phone is normalized to E.164');
set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000004","role":"authenticated"}';
select throws_ok($$ select public.apply_to_job(
 '92000000-0000-0000-0000-000000000003',true,'01012345678') $$,
 null,'already_applied','Duplicate check precedes later quota and phone work');
select lives_ok($$ select public.withdraw_application(
 (select i.application_id from s9_intern_application as i)) $$,
 'Submitted application can be withdrawn');
select throws_ok($$ select public.apply_to_job(
 '92000000-0000-0000-0000-000000000003',true,'01012345678') $$,
 null,'already_applied','Withdrawn applications cannot be resubmitted');
select throws_ok($$ select public.withdraw_application(
 (select i.application_id from s9_intern_application as i)) $$,
 null,'invalid_state','Withdrawn is terminal for applicant withdrawal');
set local role postgres;
select is(private.normalize_egyptian_phone('01012345678'),
  '+201012345678','Local Egyptian phone form normalizes');
select is(private.normalize_egyptian_phone('+20 10 1234 5678'),
  '+201012345678','Plus-20 Egyptian phone form normalizes');
select is(private.normalize_egyptian_phone('0020 10 1234 5678'),
  '+201012345678','Double-zero Egyptian phone form normalizes');
update auth.users as u set phone='123' where u.id=
  '90000000-0000-0000-0000-000000000004';
set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000004","role":"authenticated"}';
select throws_ok($$ select public.apply_to_job(
 '92000000-0000-0000-0000-000000000002',true,'01012345678') $$,
 null,'invalid_phone','Present malformed Auth phone cannot be overridden');
set local role postgres;
update auth.users as u set phone=null where u.id=
  '90000000-0000-0000-0000-000000000004';

-- Free quota first, subscription ordering, no refund, and entitlements.
set local role postgres;
update public.plans as p set is_active=true where p.code='pro_month';
select throws_ok($$ select private.grant_subscription(
 null,'basic_week',now()) $$,null,'user_not_found',
 'Grant rejects a null user first');
select throws_ok($$ select private.grant_subscription(
 '90000000-0000-0000-0000-000000000003','basic_week',null) $$,
 null,'invalid_start','Grant rejects a null start before plan lookup');
select throws_ok($$ select private.grant_subscription(
 '90000000-0000-0000-0000-000000000003','missing_plan',now()) $$,
 null,'plan_not_found','Grant rejects an unknown plan');
select throws_ok($$ select private.grant_subscription(
 '90000000-0000-0000-0000-000000000007','basic_week',now()) $$,
 null,'user_not_found','Grant rejects a user without a profile');
select private.grant_subscription(
 '90000000-0000-0000-0000-000000000003','pro_month',now()) as later_id
into temporary table s9_later_subscription;
select private.grant_subscription(
 '90000000-0000-0000-0000-000000000003','basic_week',now()) as earlier_id
into temporary table s9_earlier_subscription;
set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000003","role":"authenticated"}';
select is((select count(*)::integer from public.subscriptions),2,
  'Applicant can read own subscriptions');
select throws_ok($$ update public.subscriptions set status='cancelled' $$,
  '42501',null,'Authenticated users cannot cancel subscriptions directly');
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000004","role":"authenticated"}';
select is((select count(*)::integer from public.subscriptions),0,
  'Applicants cannot read another user subscriptions');
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000003","role":"authenticated"}';
create temp table s9_apps(application_id uuid,job_id uuid) on commit drop;
insert into s9_apps
select public.apply_to_job(
 ('92000000-0000-0000-0000-0000000001'||lpad(n::text,2,'0'))::uuid,true,null),
 ('92000000-0000-0000-0000-0000000001'||lpad(n::text,2,'0'))::uuid
from generate_series(1,4) as n;
insert into s9_apps
select public.apply_to_job(
 '92000000-0000-0000-0000-000000000003',true,null),
 '92000000-0000-0000-0000-000000000003'::uuid;
select is((select count(*)::integer
  from public.my_applications_for_jobs(
    array(select a.job_id from s9_apps as a))),5,
  'Applicant can query own application states in one batch');
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000004","role":"authenticated"}';
select is((select count(*)::integer
  from public.my_applications_for_jobs(
    array(select a.job_id from s9_apps as a))),0,
  'Applicant cannot query another user application states');
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000003","role":"authenticated"}';
set local role postgres;
select is((select count(*)::integer from public.applications as a
 where a.applicant_id='90000000-0000-0000-0000-000000000003'
 and a.quota_source='free'),3,'First three applications consume free quota');
set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000003","role":"authenticated"}';
select is((select s.applications_used from public.subscriptions as s
 where s.id=(select e.earlier_id from s9_earlier_subscription as e)),1,
 'Fourth application consumes the earliest-ending subscription');
select is((select e.free_remaining from public.get_my_entitlements() as e),0,
 'Entitlements report exhausted free quota');
select is((select e.free_used from public.get_my_entitlements() as e),3,
  'Entitlements report all three in-window free applications');
select ok((select e.free_resets_at is not null
  from public.get_my_entitlements() as e),
  'Entitlements report the next free reset while free usage exists');
select is((select e.can_apply from public.get_my_entitlements() as e),true,
 'Entitlements use the valid credential for can_apply');
select is((select e.subscription_remaining from public.get_my_entitlements() as e),58::bigint,
 'Entitlements sum remaining active subscription capacity');

select public.withdraw_application((select a.application_id from s9_apps as a limit 1));
select is((select e.free_remaining from public.get_my_entitlements() as e),0,
 'Withdrawal does not refund free quota');
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000001","role":"authenticated"}';
select public.owner_set_application_status(
 (select a.application_id from s9_apps as a
  where a.job_id='92000000-0000-0000-0000-000000000102'),'rejected');
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000003","role":"authenticated"}';
select is((select e.free_remaining from public.get_my_entitlements() as e),0,
  'Owner rejection does not refund free quota');

-- Expired free usage leaves the rolling window and restores allowance.
set local role postgres;
update public.applications as a set created_at=now()-interval '8 days'
where a.applicant_id='90000000-0000-0000-0000-000000000003'
  and a.quota_source='free';
set local role authenticated;
select is((select e.free_remaining from public.get_my_entitlements() as e),3,
 'Free allowance returns after the rolling window expires');
select is((select e.free_used from public.get_my_entitlements() as e),0,
  'Expired free applications are absent from free_used');
select is((select e.free_resets_at from public.get_my_entitlements() as e),
  null::timestamptz,'Free reset is null with no in-window free applications');

-- Snapshot immutability and current job availability.
set local role postgres;
update public.profiles as p set full_name='اسم تغير لاحقا'
where p.id='90000000-0000-0000-0000-000000000003';
update public.jobs as j set title='Changed current title',status='closed'
where j.id=(select a.job_id from s9_apps as a order by a.job_id limit 1);
set local role authenticated;
select isnt((select m.job_title from public.my_applications() as m
 where m.job_id=(select a.job_id from s9_apps as a order by a.job_id limit 1)),
 'Changed current title','Job snapshot does not change after job edits');
select is((select m.is_job_available from public.my_applications() as m
 where m.job_id=(select a.job_id from s9_apps as a order by a.job_id limit 1)),
 false,'Current availability flips when the job closes');

-- Applicant pagination and filters.
create temp table s9_page1 on commit drop as
select * from public.my_applications(null,2);
create temp table s9_page2 on commit drop as
select * from public.my_applications(null,2,
 (select p.created_at from s9_page1 as p order by p.created_at,p.application_id limit 1),
 (select p.application_id from s9_page1 as p order by p.created_at,p.application_id limit 1));
select is((select count(*)::integer from (
 select p.application_id from s9_page1 as p
 union all select p.application_id from s9_page2 as p
 ) as q),(select count(distinct q.application_id)::integer from (
 select p.application_id from s9_page1 as p
 union all select p.application_id from s9_page2 as p
 ) as q),'Applicant keyset pages contain no duplicates');
select throws_ok($$ select * from public.my_applications('bad') $$,
 null,'invalid_filter','Invalid applicant status filter is rejected');
select throws_ok($$ select * from public.my_applications(null,20,now(),null) $$,
 null,'invalid_filter','Partial applicant cursor is rejected');

-- Owner isolation, snapshot-only output, pagination, and transitions.
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000001","role":"authenticated"}';
select is((select count(*)::integer from public.owner_list_applications(
 (select a.job_id from s9_apps as a order by a.job_id desc limit 1))),1,
 'Owner can list applications for own job');
select is((select o.applicant_full_name
 from public.owner_list_applications(
  '92000000-0000-0000-0000-000000000003') as o
 where o.applicant_kind='pharmacist'),
 'أحمد محمد محمود','Applicant snapshot does not change after profile edits');
create temp table s9_owner_page1 on commit drop as
select * from public.owner_list_applications(
 '92000000-0000-0000-0000-000000000003',null,1);
create temp table s9_owner_page2 on commit drop as
select * from public.owner_list_applications(
 '92000000-0000-0000-0000-000000000003',null,1,
 (select p.created_at from s9_owner_page1 as p),
 (select p.application_id from s9_owner_page1 as p));
select is((select count(*)::integer from (
 select p.application_id from s9_owner_page1 as p
 union select p.application_id from s9_owner_page2 as p
 ) as q),2,'Owner keyset pages contain both applicants without duplication');
select throws_ok($$ select * from public.owner_list_applications(
 '92000000-0000-0000-0000-000000000008') $$,
 null,'job_not_found','Another owner job is hidden');
select throws_ok($$ select * from public.owner_list_applications(
 '92000000-0000-0000-0000-000000000001','bad') $$,
 null,'invalid_filter','Invalid owner status filter is rejected');
select throws_ok($$ select * from public.owner_list_applications(
 '92000000-0000-0000-0000-000000000001',null,20,now(),null) $$,
 null,'invalid_filter','Partial owner cursor is rejected');
select throws_ok($$ select public.owner_set_application_status(
 (select a.application_id from s9_apps as a order by a.job_id desc limit 1),'bad') $$,
 null,'invalid_status','Unknown owner target status is rejected');
select lives_ok($$ select public.owner_set_application_status(
 (select a.application_id from s9_apps as a order by a.job_id desc limit 1),
 'shortlisted') $$,'Submitted can become shortlisted');
select lives_ok($$ select public.owner_set_application_status(
 (select a.application_id from s9_apps as a order by a.job_id desc limit 1),
 'hired') $$,'Shortlisted can become hired');
select throws_ok($$ select public.owner_set_application_status(
 (select a.application_id from s9_apps as a order by a.job_id desc limit 1),
 'rejected') $$,null,'invalid_state','Hired is terminal');

set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000002","role":"authenticated"}';
select throws_ok($$ select public.owner_set_application_status(
 (select a.application_id from s9_apps as a order by a.job_id desc limit 1),
 'rejected') $$,null,'application_not_found',
 'Another owner cannot change an application');

select results_eq(
  $$ select count(*)::integer from information_schema.parameters p
     where p.specific_schema='public'
       and p.specific_name like 'owner_list_applications_%'
       and p.parameter_mode in ('OUT','INOUT')
       and p.parameter_name in ('applicant_id','email','owner_id') $$,
  $$ values(0) $$,'Owner list metadata leaks no applicant ID or email');

-- Cancelled, expired, and future subscriptions are ignored at exhaustion.
set local role postgres;
update public.subscriptions as s set status='cancelled'
where s.user_id='90000000-0000-0000-0000-000000000003';
insert into public.subscriptions(
 user_id,plan_id,status,applications_limit,applications_used,starts_at,ends_at
) values
 ('90000000-0000-0000-0000-000000000003',
  (select p.id from public.plans as p where p.code='basic_week'),
  'active',10,0,now()-interval '14 days',now()-interval '7 days'),
 ('90000000-0000-0000-0000-000000000003',
  (select p.id from public.plans as p where p.code='basic_week'),
  'active',10,0,now()+interval '1 day',now()+interval '8 days');
insert into public.applications(
 job_id,applicant_id,pharmacy_id,owner_id,status,quota_source,
 applicant_snapshot,job_snapshot,consented_at,created_at,status_changed_at
)
select ('92000000-0000-0000-0000-0000000001'||lpad(n::text,2,'0'))::uuid,
 '90000000-0000-0000-0000-000000000003',
 '91000000-0000-0000-0000-000000000001',
 '90000000-0000-0000-0000-000000000001','rejected','free',
 '{"full_name":"Applicant","kind":"pharmacist","governorate_id":991,
   "university_id":991,"graduation_year":2024,"contact_phone":"+201003333333"}',
 '{"title":"Quota fixture","pharmacy_name":"Fixture","governorate_id":991,
   "governorate_name_ar":"محافظة تطبيقات","governorate_name_en":"Applications Governorate"}',
 now(),now(),now()
from generate_series(10,12) as n;
set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000003","role":"authenticated"}';
select throws_ok($$ select public.apply_to_job(
 '92000000-0000-0000-0000-000000000113',true,null) $$,
 null,'quota_exhausted',
 'Cancelled, expired, and future subscriptions cannot satisfy exhausted free quota');

-- Rolling hard cap and quota exhaustion use all statuses and never overdraw.
set local role postgres;
insert into public.applications(
 job_id,applicant_id,pharmacy_id,owner_id,status,quota_source,
 applicant_snapshot,job_snapshot,consented_at,created_at,status_changed_at
)
select ('92000000-0000-0000-0000-0000000001'||lpad(n::text,2,'0'))::uuid,
 '90000000-0000-0000-0000-000000000004',
 '91000000-0000-0000-0000-000000000001',
 '90000000-0000-0000-0000-000000000001',
 case when n%2=0 then 'rejected' else 'withdrawn' end,'free',
 '{"full_name":"Intern","kind":"intern","governorate_id":991,
   "university_id":991,"graduation_year":2027,"contact_phone":"+201012345678"}',
 '{"title":"Cap fixture","pharmacy_name":"Fixture","governorate_id":991,
   "governorate_name_ar":"محافظة تطبيقات","governorate_name_en":"Applications Governorate"}',
 now(),now()-pg_catalog.make_interval(mins => n),now()
from generate_series(1,20) as n;
set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000004","role":"authenticated"}';
select throws_ok($$ select public.apply_to_job(
 '92000000-0000-0000-0000-000000000002',true,'01012345678') $$,
 null,'too_many_applications_today','All statuses count toward the 24-hour cap');
select throws_ok($$ select public.withdraw_application(
 'ffffffff-ffff-ffff-ffff-ffffffffffff') $$,
 null,'application_not_found','Unknown applicant application is hidden');

set local role postgres;
select results_eq(
  $$ select count(*)::integer from public.subscriptions as s
     where s.applications_used > s.applications_limit $$,
  $$ values(0) $$,'Subscription usage never exceeds its limit');

-- Definition checks document the lock order and exact visibility/count logic.
select like(pg_catalog.pg_get_functiondef(
  'private.apply_to_job(uuid,boolean,text)'::regprocedure),
  '%from public.profiles%for update%from public.subscriptions%for update%',
  'Apply definition locks profile before subscription');
select like(pg_catalog.pg_get_functiondef(
  'private.withdraw_application(uuid)'::regprocedure),
  '%from public.profiles%for update%from public.applications%for update%',
  'Withdraw definition locks profile before application');
select like(pg_catalog.pg_get_functiondef(
  'private.apply_to_job(uuid,boolean,text)'::regprocedure),
  '%a.created_at > v_now - v_constants.hard_window%',
  'Apply uses the rolling hard window');

-- Regression: Step 8 seeker and owner job functions remain callable.
set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000003","role":"authenticated"}';
select lives_ok($$ select * from public.search_jobs(991) $$,
  'Existing seeker search still works');
select lives_ok($$ select * from public.get_job_details(
 '92000000-0000-0000-0000-000000000003') $$,
 'Existing seeker details still work');
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000001","role":"authenticated"}';
select lives_ok($$ select j.id,j.status from public.jobs as j $$,
  'Existing owner job access still works');
select lives_ok($$ select public.close_job(
 '92000000-0000-0000-0000-000000000130') $$,
 'Existing owner close-job RPC still works');
select lives_ok($$ select public.reopen_job(
 '92000000-0000-0000-0000-000000000130',7) $$,
 'Existing owner reopen-job RPC still works');
select lives_ok($$ select * from public.start_pharmacy_verification(
 '91000000-0000-0000-0000-000000000003','manager','national_id',
 'محمود حسن علي',true,false) $$,
 'Existing pharmacy verification start still works');
set local "request.jwt.claims" to
  '{"sub":"90000000-0000-0000-0000-000000000006","role":"authenticated"}';
select lives_ok($$ select * from public.start_verification(
 'syndicate_card','S9-REGRESSION',1,
 (now() at time zone 'Africa/Cairo')::date+365,null,true,false) $$,
 'Existing practitioner verification start still works');

select * from finish();
rollback;
