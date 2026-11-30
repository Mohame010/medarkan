-- pgTAP coverage for Step 14b consultant verification.
begin;
select * from no_plan();

insert into auth.users(id,email) values
 ('14b00000-0000-4000-8000-000000000001','14b-consultant1@example.com'),
 ('14b00000-0000-4000-8000-000000000002','14b-consultant2@example.com'),
 ('14b00000-0000-4000-8000-000000000003','14b-admin1@example.com'),
 ('14b00000-0000-4000-8000-000000000004','14b-admin2@example.com'),
 ('14b00000-0000-4000-8000-000000000005','14b-normal@example.com'),
 ('14b00000-0000-4000-8000-000000000006','14b-shared@example.com'),
 ('14b00000-0000-4000-8000-000000000007','14b-own-admin@example.com'),
 ('14b00000-0000-4000-8000-000000000008','14b-missing-profile@example.com')
on conflict(id) do nothing;
update public.profiles set full_name = case id
  when '14b00000-0000-4000-8000-000000000001' then 'أحمد محمد محمود'
  when '14b00000-0000-4000-8000-000000000002' then 'سارة محمد محمود'
  when '14b00000-0000-4000-8000-000000000006' then 'خالد محمد محمود'
  when '14b00000-0000-4000-8000-000000000007' then 'منى محمد محمود'
  else 'مسؤول اختبار النظام' end
where id::text like '14b00000-%';
insert into public.bar_branches(id,name_ar,name_en,is_active)
overriding system value values
 (1491,'نقابة محامي اختبار 14ب','Step 14B Bar',true),
 (1492,'نقابة محامي اختبار أخرى','Step 14B Other Bar',true)
on conflict(id) do update set is_active=true;
insert into public.syndicate_branches(id,name_ar,name_en,is_active)
overriding system value values
 (1491,'نقابة صيادلة اختبار 14ب','Step 14B Syndicate',true)
on conflict(id) do update set is_active=true;
insert into public.governorates(id,name_ar,name_en,is_active)
overriding system value values
 (1491,'محافظة اختبار 14ب','Step 14B Governorate',true)
on conflict(id) do update set is_active=true;
insert into public.user_roles(user_id,role) values
 ('14b00000-0000-4000-8000-000000000001','legal_consultant'),
 ('14b00000-0000-4000-8000-000000000002','legal_consultant'),
 ('14b00000-0000-4000-8000-000000000006','legal_consultant'),
 ('14b00000-0000-4000-8000-000000000006','pharmacist'),
 ('14b00000-0000-4000-8000-000000000006','pharmacy_owner'),
 ('14b00000-0000-4000-8000-000000000007','legal_consultant'),
 ('14b00000-0000-4000-8000-000000000008','legal_consultant')
on conflict do nothing;
insert into public.consultant_profiles(
 user_id,bar_registration_number,bar_branch_id,bar_grade,
 bar_first_registration_year,bio,hourly_rate_piasters
) values
 ('14b00000-0000-4000-8000-000000000001','BAR-14B-1',1491,'appeal_courts',2010,'',20000),
 ('14b00000-0000-4000-8000-000000000002','BAR-14B-1',1491,'primary_courts',2015,'',20000),
 ('14b00000-0000-4000-8000-000000000006','BAR-14B-6',1492,'primary_courts',2018,'',20000),
 ('14b00000-0000-4000-8000-000000000007','BAR-14B-7',1492,'primary_courts',2018,'',20000);
insert into public.pharmacies(
 id,owner_id,name,license_holder_name,manager_name,license_number,
 governorate_id,address,status
) values(
 '14b10000-0000-4000-8000-000000000006',
 '14b00000-0000-4000-8000-000000000006','صيدلية اختبار مشتركة',
 'خالد محمد محمود','خالد محمد محمود','PH-14B',1491,
 'عنوان صيدلية اختبار طويل ومفصل','unverified'
);
insert into public.admin_users(user_id) values
 ('14b00000-0000-4000-8000-000000000003'),
 ('14b00000-0000-4000-8000-000000000004'),
 ('14b00000-0000-4000-8000-000000000007')
on conflict do nothing;
delete from public.profiles
where id='14b00000-0000-4000-8000-000000000008';

select has_table('public','consultant_verification_requests','Consultant requests exist');
select has_table('public','consultant_credentials','Consultant credentials exist');
select has_table('public','consultant_verification_audit','Consultant audit exists');
select ok(c.relrowsecurity,'RLS enabled on '||c.relname)
from pg_catalog.pg_class as c
join pg_catalog.pg_namespace as n on n.oid=c.relnamespace
where n.nspname='public' and c.relname in (
 'consultant_verification_requests','consultant_credentials',
 'consultant_verification_audit'
);
select ok(not exists(
 select 1 from pg_catalog.pg_proc as p
 join pg_catalog.pg_namespace as n on n.oid=p.pronamespace,
 lateral pg_catalog.aclexplode(coalesce(p.proacl,pg_catalog.acldefault('f',p.proowner))) as a
 where n.nspname in ('public','private')
   and p.proname in (
    'issue_verification_challenge','verification_slot_allowed',
    'verification_lease_active','has_current_consultant_credential',
    'start_consultant_verification','submit_consultant_verification',
    'admin_list_consultant_queue','admin_claim_consultant_verification',
    'admin_release_consultant_verification',
    'admin_decide_consultant_verification',
    'prevent_consultant_verification_audit_change',
    'check_consultant_bar_fields_lock','notify_consultant_verification_decided'
   ) and a.grantee=0 and a.privilege_type='EXECUTE'
), 'PUBLIC cannot execute any Step 14b function');
select ok(not has_function_privilege(
 'anon','public.start_consultant_verification(smallint,boolean,boolean)','execute'
), 'Anon cannot start consultant verification');
select ok(not has_function_privilege(
 'anon','public.submit_consultant_verification(uuid)','execute'
), 'Anon cannot submit consultant verification');

set local role anon;
select throws_ok($$select count(*) from public.consultant_verification_requests$$,
 '42501',null,'Anon cannot read consultant requests');
select throws_ok($$select count(*) from public.consultant_credentials$$,
 '42501',null,'Anon cannot read consultant credentials');

set local role authenticated;
set local "request.jwt.claims" to '{"role":"authenticated"}';
select throws_ok(
 $$select * from public.start_consultant_verification(2026::smallint,true,false)$$,
 null,'unauthorized','Missing subject is unauthorized');
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000008","role":"authenticated"}';
select throws_ok(
 $$select * from public.start_consultant_verification(extract(year from (now() at time zone 'Africa/Cairo'))::smallint,true,false)$$,
 null,'profile_missing','Missing base profile is rejected first');
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000005","role":"authenticated"}';
select throws_ok(
 $$select * from public.start_consultant_verification(extract(year from (now() at time zone 'Africa/Cairo'))::smallint,true,false)$$,
 null,'wrong_role','Consultant role is required');
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000001","role":"authenticated"}';
select throws_ok(
 $$select * from public.start_consultant_verification(extract(year from (now() at time zone 'Africa/Cairo'))::smallint,false,false)$$,
 null,'consent_required','Consent is required');
select throws_ok(
 $$select * from public.start_consultant_verification((extract(year from (now() at time zone 'Africa/Cairo'))::smallint-2)::smallint,true,false)$$,
 null,'invalid_proof_year','Only current or previous proof year is allowed');
select throws_ok(
 $$select * from public.start_consultant_verification(extract(year from (now() at time zone 'Africa/Cairo'))::smallint,true,true)$$,
 null,'renewal_not_available','Renewal requires an eligible credential');

create temp table s14b_start on commit drop as
select * from public.start_consultant_verification(
 extract(year from (now() at time zone 'Africa/Cairo'))::smallint,true,false
);
select is((select char_length(challenge_code) from s14b_start),6,
 'Challenge code has six characters');
select is((select verification_attempt_count from public.profiles
 where id='14b00000-0000-4000-8000-000000000001'),1,
 'First start consumes one shared attempt');
create temp table s14b_resume on commit drop as
select * from public.start_consultant_verification(
 extract(year from (now() at time zone 'Africa/Cairo'))::smallint,true,false
);
select results_eq(
 $$select request_id,challenge_code,upload_batch_id from s14b_resume$$,
 $$select request_id,challenge_code,upload_batch_id from s14b_start$$,
 'Unexpired draft resumes with the same request, code, and batch');
select is((select verification_attempt_count from public.profiles
 where id='14b00000-0000-4000-8000-000000000001'),1,
 'Resume does not consume another attempt');
select throws_ok($$select claimed_by from public.consultant_verification_requests$$,
 '42501',null,'Client cannot read claim identity');
select throws_ok($$select reviewed_by from public.consultant_verification_requests$$,
 '42501',null,'Client cannot read reviewer identity');
select throws_ok($$update public.consultant_verification_requests set status='approved'$$,
 '42501',null,'Client cannot write consultant requests');
select throws_ok($$select count(*) from public.consultant_verification_audit$$,
 '42501',null,'Clients cannot read consultant audit');
select is(private.can_upload_verification_file(
 'pharmacist-verification','14b00000-0000-4000-8000-000000000001/'||
 (select upload_batch_id from s14b_start)||'/bar-front.jpg'),true,
 'Consultant draft accepts consultant slot');
select is(private.can_upload_verification_file(
 'pharmacist-verification','14b00000-0000-4000-8000-000000000001/'||
 (select upload_batch_id from s14b_start)||'/card-front.jpg'),false,
 'Consultant draft rejects practitioner slot');
select is(private.can_upload_verification_file(
 'pharmacist-verification','14b00000-0000-4000-8000-000000000001/'||
 (select upload_batch_id from s14b_start)||'/license.jpg'),false,
 'Consultant draft rejects pharmacy slot');
select throws_ok(
 $$select public.submit_consultant_verification((select request_id from s14b_start))$$,
 null,'missing_files','All four JPEG slots are required');

set local role postgres;
insert into storage.objects(id,bucket_id,name,owner_id,metadata)
select extensions.gen_random_uuid(),'pharmacist-verification',
 '14b00000-0000-4000-8000-000000000001/'||s.upload_batch_id||'/'||x.slot,
 '14b00000-0000-4000-8000-000000000001','{"mimetype":"image/jpeg"}'::jsonb
from s14b_start as s cross join pg_catalog.unnest(array[
 'bar-front.jpg','bar-back.jpg','selfie.jpg','proof.jpg'
]) as x(slot);
set local role authenticated;
select lives_ok(
 $$select public.submit_consultant_verification((select request_id from s14b_start))$$,
 'Complete consultant request submits');
select is((select submitted_full_name from public.consultant_verification_requests
 where id=(select request_id from s14b_start)),'أحمد محمد محمود',
 'Submission snapshots the profile name');
select throws_ok(
 $$select * from public.start_consultant_verification(extract(year from (now() at time zone 'Africa/Cairo'))::smallint,true,false)$$,
 null,'request_pending','A pending request blocks another start');

set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000005","role":"authenticated","aal":"aal2"}';
select throws_ok($$select * from public.admin_list_consultant_queue()$$,
 null,'forbidden','Normal user cannot list consultant queue');
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000003","role":"authenticated","aal":"aal1"}';
select throws_ok($$select * from public.admin_list_consultant_queue()$$,
 null,'forbidden','AAL1 admin cannot list consultant queue');
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000003","role":"authenticated","aal":"aal2"}';
select is((select count(*)::integer from public.admin_list_consultant_queue()),1,
 'AAL2 admin sees pending consultant request');
select is(private.can_admin_read_verification_file(
 'pharmacist-verification','14b00000-0000-4000-8000-000000000001/'||
 (select upload_batch_id from s14b_start)||'/proof.jpg'),false,
 'Admin cannot read an unclaimed consultant file');
select lives_ok(
 $$select * from public.admin_claim_consultant_verification((select request_id from s14b_start))$$,
 'Admin claims consultant request');
select is(private.can_admin_read_verification_file(
 'pharmacist-verification','14b00000-0000-4000-8000-000000000001/'||
 (select upload_batch_id from s14b_start)||'/proof.jpg'),true,
 'Claiming admin can read an allowed consultant slot');
select is(private.can_admin_read_verification_file(
 'pharmacist-verification','14b00000-0000-4000-8000-000000000001/'||
 (select upload_batch_id from s14b_start)||'/id-front.jpg'),false,
 'Consultant claim cannot expose pharmacy slots');
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000004","role":"authenticated","aal":"aal2"}';
select throws_ok(
 $$select * from public.admin_claim_consultant_verification((select request_id from s14b_start))$$,
 null,'already_claimed','Active lease blocks another admin');
select throws_ok(
 $$select public.admin_decide_consultant_verification((select request_id from s14b_start),'approve',null)$$,
 null,'not_claimed_by_you','Only current claimer may decide');
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000003","role":"authenticated","aal":"aal2"}';
select throws_ok(
 $$select public.admin_decide_consultant_verification((select request_id from s14b_start),'bad',null)$$,
 null,'invalid_decision','Decision code is validated');
select throws_ok(
 $$select public.admin_decide_consultant_verification((select request_id from s14b_start),'reject',null)$$,
 null,'invalid_reason','Negative decision requires a reason');
select lives_ok(
 $$select public.admin_release_consultant_verification((select request_id from s14b_start))$$,
 'Claiming admin can release');
select lives_ok(
 $$select * from public.admin_claim_consultant_verification((select request_id from s14b_start))$$,
 'Released request can be reclaimed');
select lives_ok(
 $$select public.admin_decide_consultant_verification((select request_id from s14b_start),'approve',null)$$,
 'Admin approves consultant');

set local role postgres;
select is((select status from public.consultant_verification_requests
 where id=(select request_id from s14b_start)),'approved','Request is approved');
select is((select verification_status from public.profiles
 where id='14b00000-0000-4000-8000-000000000001'),'verified',
 'Approval verifies the base profile');
select ok((select first_verified_at is not null and is_listed
 from public.consultant_profiles
 where user_id='14b00000-0000-4000-8000-000000000001'),
 'Approval sets first verification and listing intent');
select is((select expires_on from public.consultant_credentials
 where user_id='14b00000-0000-4000-8000-000000000001'),
 make_date(extract(year from (now() at time zone 'Africa/Cairo'))::integer,12,31),
 'Credential expires on December 31 of proof year');
select is((select count(*)::integer from public.notifications
 where user_id='14b00000-0000-4000-8000-000000000001'
   and event_type='consultant_verification_decided'),1,
 'Approval emits consultant verification notification');
select ok(private.has_current_consultant_credential(
 '14b00000-0000-4000-8000-000000000001'),
 'Current approved consultant is eligible for derived visibility');
update public.consultant_profiles set is_suspended=true
where user_id='14b00000-0000-4000-8000-000000000001';
select is(private.has_current_consultant_credential(
 '14b00000-0000-4000-8000-000000000001'),false,
 'Suspended consultant is hidden by derived eligibility');
update public.consultant_profiles set is_suspended=false
where user_id='14b00000-0000-4000-8000-000000000001';
set local role authenticated;
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000001","role":"authenticated"}';
select is((select count(*)::integer from public.consultant_verification_requests),1,
 'Request owner can read own consultant request history');
select is((select count(*)::integer from public.consultant_credentials),1,
 'Credential owner can read own credential');
select throws_ok(
 $$insert into public.consultant_credentials(
  user_id,bar_registration_number,bar_branch_id,proof_year,expires_on,
  verified_at,first_verified_at,verified_by,request_id
 ) values(
  '14b00000-0000-4000-8000-000000000001','DIRECT',1491,
  extract(year from (now() at time zone 'Africa/Cairo'))::smallint,
  make_date(extract(year from (now() at time zone 'Africa/Cairo'))::integer,12,31),
  now(),now(),'14b00000-0000-4000-8000-000000000003',
  (select request_id from s14b_start)
 )$$,'42501',null,'Client cannot write consultant credentials');
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000002","role":"authenticated"}';
select is((select count(*)::integer from public.consultant_verification_requests),0,
 'Other consultant cannot read request history');
select is((select count(*)::integer from public.consultant_credentials),0,
 'Other consultant cannot read credential');
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000001","role":"authenticated"}';
select throws_ok(
 $$select public.submit_consultant_verification((select request_id from s14b_start))$$,
 null,'invalid_state','Closed request cannot be submitted again');
select throws_ok(
 $$select public.submit_consultant_verification('14b99999-0000-4000-8000-000000000001')$$,
 null,'request_not_found','Unknown request is not exposed');

-- Expire the credential to exercise renewal independently of the calendar date.
set local role postgres;
update public.consultant_credentials set
 proof_year=(extract(year from (now() at time zone 'Africa/Cairo'))::smallint-1)::smallint,
 expires_on=make_date(extract(year from (now() at time zone 'Africa/Cairo'))::integer-1,12,31)
where user_id='14b00000-0000-4000-8000-000000000001';
create temp table s14b_first_verified on commit drop as
select first_verified_at from public.consultant_credentials
where user_id='14b00000-0000-4000-8000-000000000001';
select is(private.has_current_consultant_credential(
 '14b00000-0000-4000-8000-000000000001'),false,
 'Expired consultant is hidden by derived eligibility');

set local role authenticated;
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000001","role":"authenticated"}';
select throws_ok(
 $$select * from public.start_consultant_verification(extract(year from (now() at time zone 'Africa/Cairo'))::smallint,true,false)$$,
 null,'already_verified','Existing credential requires renewal mode');
create temp table s14b_renew on commit drop as
select * from public.start_consultant_verification(
 extract(year from (now() at time zone 'Africa/Cairo'))::smallint,true,true
);
set local role postgres;
insert into storage.objects(id,bucket_id,name,owner_id,metadata)
select extensions.gen_random_uuid(),'pharmacist-verification',
 '14b00000-0000-4000-8000-000000000001/'||s.upload_batch_id||'/'||x.slot,
 '14b00000-0000-4000-8000-000000000001','{"mimetype":"image/jpeg"}'::jsonb
from s14b_renew as s cross join pg_catalog.unnest(array[
 'bar-front.jpg','bar-back.jpg','selfie.jpg','proof.jpg'
]) as x(slot);
set local role authenticated;
select lives_ok(
 $$select public.submit_consultant_verification((select request_id from s14b_renew))$$,
 'Renewal submits');
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000003","role":"authenticated","aal":"aal2"}';
select lives_ok(
 $$select * from public.admin_claim_consultant_verification((select request_id from s14b_renew))$$,
 'Admin claims renewal');
select lives_ok(
 $$select public.admin_decide_consultant_verification((select request_id from s14b_renew),'needs_resubmission','proof_not_current')$$,
 'Admin requests renewal resubmission');
set local role postgres;
select is((select verification_status from public.profiles
 where id='14b00000-0000-4000-8000-000000000001'),'verified',
 'Renewal resubmission never downgrades verified profile');
select ok((select is_listed from public.consultant_profiles
 where user_id='14b00000-0000-4000-8000-000000000001'),
 'Renewal resubmission preserves listing intent');

-- A new renewal after rejection can be approved and preserves first_verified_at.
set local role authenticated;
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000001","role":"authenticated"}';
create temp table s14b_renew2 on commit drop as
select * from public.start_consultant_verification(
 extract(year from (now() at time zone 'Africa/Cairo'))::smallint,true,true
);
set local role postgres;
insert into storage.objects(id,bucket_id,name,owner_id,metadata)
select extensions.gen_random_uuid(),'pharmacist-verification',
 '14b00000-0000-4000-8000-000000000001/'||s.upload_batch_id||'/'||x.slot,
 '14b00000-0000-4000-8000-000000000001','{"mimetype":"image/jpeg"}'::jsonb
from s14b_renew2 as s cross join pg_catalog.unnest(array[
 'bar-front.jpg','bar-back.jpg','selfie.jpg','proof.jpg'
]) as x(slot);
set local role authenticated;
select public.submit_consultant_verification((select request_id from s14b_renew2));
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000003","role":"authenticated","aal":"aal2"}';
select * from public.admin_claim_consultant_verification(
 (select request_id from s14b_renew2));
select public.admin_decide_consultant_verification(
 (select request_id from s14b_renew2),'approve',null);
set local role postgres;
select is((select first_verified_at from public.consultant_credentials
 where user_id='14b00000-0000-4000-8000-000000000001'),
 (select first_verified_at from s14b_first_verified),
 'Credential first_verified_at survives renewal');
select is((select first_verified_at from public.consultant_profiles
 where user_id='14b00000-0000-4000-8000-000000000001'),
 (select first_verified_at from s14b_first_verified),
 'Profile first_verified_at survives renewal');

-- A rejected renewal also preserves the approved identity state.
insert into public.consultant_verification_requests(
 id,user_id,status,request_purpose,bar_registration_number,bar_branch_id,
 bar_grade,bar_first_registration_year,proof_year,upload_batch_id,
 challenge_code,challenge_expires_at,consented_at,submitted_at,submitted_full_name
) values(
 '14b20000-0000-4000-8000-000000000001',
 '14b00000-0000-4000-8000-000000000001','pending','renewal','BAR-14B-1',1491,
 'appeal_courts',2010,extract(year from (now() at time zone 'Africa/Cairo'))::smallint,
 '14b30000-0000-4000-8000-000000000001','REJ001',now()+interval '30 minutes',
 now(),now(),'أحمد محمد محمود'
);
set local role authenticated;
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000003","role":"authenticated","aal":"aal2"}';
select * from public.admin_claim_consultant_verification(
 '14b20000-0000-4000-8000-000000000001');
select public.admin_decide_consultant_verification(
 '14b20000-0000-4000-8000-000000000001','reject','proof_not_current');
set local role postgres;
select is((select verification_status from public.profiles
 where id='14b00000-0000-4000-8000-000000000001'),'verified',
 'Rejected renewal never downgrades verified profile');
select ok((select is_listed from public.consultant_profiles
 where user_id='14b00000-0000-4000-8000-000000000001'),
 'Rejected renewal preserves listing intent');

-- Duplicate number approval maps to the stable uniqueness error.
set local role authenticated;
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000002","role":"authenticated"}';
create temp table s14b_duplicate on commit drop as
select * from public.start_consultant_verification(
 extract(year from (now() at time zone 'Africa/Cairo'))::smallint,true,false
);
set local role postgres;
insert into storage.objects(id,bucket_id,name,owner_id,metadata)
select extensions.gen_random_uuid(),'pharmacist-verification',
 '14b00000-0000-4000-8000-000000000002/'||s.upload_batch_id||'/'||x.slot,
 '14b00000-0000-4000-8000-000000000002','{"mimetype":"image/jpeg"}'::jsonb
from s14b_duplicate as s cross join pg_catalog.unnest(array[
 'bar-front.jpg','bar-back.jpg','selfie.jpg','proof.jpg'
]) as x(slot);
set local role authenticated;
select public.submit_consultant_verification((select request_id from s14b_duplicate));
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000003","role":"authenticated","aal":"aal2"}';
select * from public.admin_claim_consultant_verification(
 (select request_id from s14b_duplicate));
select throws_ok(
 $$select public.admin_decide_consultant_verification((select request_id from s14b_duplicate),'approve',null)$$,
 null,'registration_number_taken','Duplicate verified bar number is rejected');

-- Shared generation counter: consultant plus practitioner exhausts pharmacy.
set local role authenticated;
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000006","role":"authenticated"}';
select * from public.start_consultant_verification(
 extract(year from (now() at time zone 'Africa/Cairo'))::smallint,true,false);
select * from public.start_verification(
 'syndicate_card','SHARED-14B',1491::smallint,
 (now() at time zone 'Africa/Cairo')::date+30,null,true,true);
select * from public.start_verification(
 'syndicate_card','SHARED-14B',1491::smallint,
 (now() at time zone 'Africa/Cairo')::date+30,null,true,true);
select * from public.start_verification(
 'syndicate_card','SHARED-14B',1491::smallint,
 (now() at time zone 'Africa/Cairo')::date+30,null,true,true);
select * from public.start_verification(
 'syndicate_card','SHARED-14B',1491::smallint,
 (now() at time zone 'Africa/Cairo')::date+30,null,true,true);
select throws_ok(
 $$select * from public.start_pharmacy_verification(
  '14b10000-0000-4000-8000-000000000006','manager','national_id',
  'خالد محمد محمود',true,true)$$,
 null,'too_many_attempts','All three request types share the five-attempt limit');
select like(pg_get_functiondef(
 'private.start_verification(text,text,smallint,date,integer,boolean,boolean)'::regprocedure
), '%issue_verification_challenge%',
 'Practitioner start uses shared challenge helper');
select like(pg_get_functiondef(
 'private.start_pharmacy_verification(uuid,text,text,text,boolean,boolean)'::regprocedure
), '%issue_verification_challenge%',
 'Pharmacy start uses shared challenge helper');
select is(private.can_upload_verification_file(
 'pharmacist-verification','14b00000-0000-4000-8000-000000000006/'||
 (select upload_batch_id from public.verification_requests
  where user_id='14b00000-0000-4000-8000-000000000006'
    and status='draft')||'/bar-front.jpg'),false,
 'Practitioner batch rejects consultant slot');
set local role postgres;
insert into public.pharmacy_verification_requests(
 pharmacy_id,user_id,applicant_relation,applicant_id_type,applicant_full_name,
 upload_batch_id,challenge_code,challenge_expires_at,consented_at
) values(
 '14b10000-0000-4000-8000-000000000006',
 '14b00000-0000-4000-8000-000000000006','manager','national_id',
 'خالد محمد محمود','14b30000-0000-4000-8000-000000000006','PHA006',
 now()+interval '30 minutes',now()
);
set local role authenticated;
select is(private.can_upload_verification_file(
 'pharmacist-verification',
 '14b00000-0000-4000-8000-000000000006/14b30000-0000-4000-8000-000000000006/bar-front.jpg'
),false,'Pharmacy batch rejects consultant slot');
set local role postgres;
update public.consultant_verification_requests
set challenge_expires_at=now()-interval '1 minute'
where user_id='14b00000-0000-4000-8000-000000000006' and status='draft';
set local role authenticated;
select throws_ok(
 $$select public.submit_consultant_verification(
  (select id from public.consultant_verification_requests
   where user_id='14b00000-0000-4000-8000-000000000006' and status='draft'))$$,
 null,'challenge_expired','Expired consultant challenge cannot submit');

-- Own-review prohibition.
set local role postgres;
insert into public.consultant_verification_requests(
 id,user_id,status,request_purpose,bar_registration_number,bar_branch_id,
 bar_grade,bar_first_registration_year,proof_year,upload_batch_id,
 challenge_code,challenge_expires_at,consented_at,submitted_at,submitted_full_name
) values(
 '14b20000-0000-4000-8000-000000000007',
 '14b00000-0000-4000-8000-000000000007','pending','new','BAR-14B-7',1492,
 'primary_courts',2018,extract(year from (now() at time zone 'Africa/Cairo'))::smallint,
 '14b30000-0000-4000-8000-000000000007','OWN007',now()+interval '30 minutes',
 now(),now(),'منى محمد محمود'
);
set local role authenticated;
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000007","role":"authenticated","aal":"aal2"}';
select throws_ok(
 $$select * from public.admin_claim_consultant_verification(
  '14b20000-0000-4000-8000-000000000007')$$,
 null,'cannot_review_own','Admin cannot claim own consultant request');

-- Previous-year proof may be reviewed but cannot be approved as current.
set local role postgres;
insert into public.consultant_verification_requests(
 id,user_id,status,request_purpose,bar_registration_number,bar_branch_id,
 bar_grade,bar_first_registration_year,proof_year,upload_batch_id,
 challenge_code,challenge_expires_at,consented_at,submitted_at,submitted_full_name
) values(
 '14b20000-0000-4000-8000-000000000004',
 '14b00000-0000-4000-8000-000000000005','pending','new','OLD-PROOF',1492,
 'primary_courts',2018,
 (extract(year from (now() at time zone 'Africa/Cairo'))::smallint-1)::smallint,
 '14b30000-0000-4000-8000-000000000004','OLD004',now()+interval '30 minutes',
 now(),now(),'مسؤول اختبار النظام'
);
set local role authenticated;
set local "request.jwt.claims" to
 '{"sub":"14b00000-0000-4000-8000-000000000003","role":"authenticated","aal":"aal2"}';
select * from public.admin_claim_consultant_verification(
 '14b20000-0000-4000-8000-000000000004');
select throws_ok(
 $$select public.admin_decide_consultant_verification(
  '14b20000-0000-4000-8000-000000000004','approve',null)$$,
 null,'invalid_expiry','Expired previous-year proof cannot be approved');
select public.admin_decide_consultant_verification(
 '14b20000-0000-4000-8000-000000000004','reject','proof_not_current');

-- Purge listing keeps pending and fresh drafts, then marks closed empty batches.
set local role postgres;
insert into storage.objects(id,bucket_id,name,owner_id,metadata) values(
 extensions.gen_random_uuid(),'pharmacist-verification',
 '14b00000-0000-4000-8000-000000000007/14b30000-0000-4000-8000-000000000007/bar-front.jpg',
 '14b00000-0000-4000-8000-000000000007','{"mimetype":"image/jpeg"}'::jsonb
);
insert into public.consultant_verification_requests(
 id,user_id,status,request_purpose,bar_registration_number,bar_branch_id,
 bar_grade,bar_first_registration_year,proof_year,upload_batch_id,
 challenge_code,challenge_expires_at,consented_at
) values(
 '14b20000-0000-4000-8000-000000000006',
 '14b00000-0000-4000-8000-000000000005','draft','new','FRESH-14B',1492,
 'primary_courts',2018,extract(year from (now() at time zone 'Africa/Cairo'))::smallint,
 '14b30000-0000-4000-8000-000000000008','FRS008',now()+interval '30 minutes',now()
);
insert into storage.objects(id,bucket_id,name,owner_id,metadata) values(
 extensions.gen_random_uuid(),'pharmacist-verification',
 '14b00000-0000-4000-8000-000000000005/14b30000-0000-4000-8000-000000000008/proof.jpg',
 '14b00000-0000-4000-8000-000000000005','{"mimetype":"image/jpeg"}'::jsonb
);
insert into public.consultant_verification_requests(
 id,user_id,status,request_purpose,bar_registration_number,bar_branch_id,
 bar_grade,bar_first_registration_year,proof_year,upload_batch_id,
 challenge_code,challenge_expires_at,consented_at,reviewed_at
) values(
 '14b20000-0000-4000-8000-000000000005',
 '14b00000-0000-4000-8000-000000000005','rejected','new','PURGE-14B',1492,
 'primary_courts',2018,extract(year from (now() at time zone 'Africa/Cairo'))::smallint,
 '14b30000-0000-4000-8000-000000000005','PUR005',now(),now(),now()
);
set local role service_role;
select is((select count(*)::integer
 from private.list_purgeable_verification_files(1000) as p(name)
 where p.name like '%000000000007/bar-front.jpg'),0,
 'Pending consultant request remains in purge keep set');
select is((select count(*)::integer
 from private.list_purgeable_verification_files(1000) as p(name)
 where p.name like '%000000000008/proof.jpg'),0,
 'Fresh consultant draft remains in purge keep set');
select is(private.mark_verification_files_purged(500) > 0,true,
 'Purge marking processes a closed consultant request');
set local role postgres;
select ok((select files_deleted_at is not null
 from public.consultant_verification_requests
 where id='14b20000-0000-4000-8000-000000000005'),
 'Closed consultant request is marked purged');
select is((select count(*)::integer from public.consultant_verification_audit
 where request_id='14b20000-0000-4000-8000-000000000005'
   and action='files_purged'),1,'Consultant purge is audited');

-- Existing notification types and admin queues remain present.
select like((select pg_get_constraintdef(oid) from pg_catalog.pg_constraint
 where conname='notifications_event_type_check'),
 '%practitioner_verification_decided%','Practitioner notification remains allowed');
select like((select pg_get_constraintdef(oid) from pg_catalog.pg_constraint
 where conname='notifications_event_type_check'),
 '%pharmacy_verification_decided%','Pharmacy notification remains allowed');
select ok(has_function_privilege('authenticated',
 'public.admin_list_verification_queue(integer,timestamp with time zone,uuid)','execute'),
 'Practitioner admin queue grant remains');
select ok(has_function_privilege('authenticated',
 'public.admin_list_pharmacy_queue(integer,timestamp with time zone,uuid)','execute'),
 'Pharmacy admin queue grant remains');

select * from finish();
rollback;
