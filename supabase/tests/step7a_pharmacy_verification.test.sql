-- pgTAP tests for Step 7a pharmacy verification. Run against a fresh local DB.
begin;
select * from no_plan();

insert into auth.users (id, email) values
 ('71000000-0000-0000-0000-000000000001','step7-owner1@example.com'),
 ('71000000-0000-0000-0000-000000000002','step7-owner2@example.com'),
 ('71000000-0000-0000-0000-000000000003','step7-admin@example.com'),
 ('71000000-0000-0000-0000-000000000004','step7-license-holder@example.com')
on conflict (id) do nothing;
insert into public.user_roles (user_id, role) values
 ('71000000-0000-0000-0000-000000000001','pharmacy_owner'),
 ('71000000-0000-0000-0000-000000000001','pharmacist'),
 ('71000000-0000-0000-0000-000000000002','pharmacy_owner')
on conflict do nothing;
insert into public.admin_users(user_id)
values ('71000000-0000-0000-0000-000000000003') on conflict do nothing;
insert into public.governorates(id,name_ar,name_en,is_active)
overriding system value values (971,'محافظة 7أ','Step 7a',true)
on conflict(id) do update set is_active=true;
insert into public.syndicate_branches(id,name_ar,name_en,is_active)
overriding system value values (971,'فرع 7أ','Step 7a branch',true)
on conflict(id) do update set is_active=true;

-- No new function is executable by PUBLIC. Private and public implementations
-- are both denied to anon except through the authenticated grants shown later.
select ok(not exists (
  select 1 from pg_proc p join pg_namespace n on n.oid=p.pronamespace,
    lateral aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) a
  where n.nspname in ('public','private')
    and p.proname in ('add_pharmacy','update_pharmacy_details',
      'start_pharmacy_verification','submit_pharmacy_verification',
      'admin_list_pharmacy_queue','admin_claim_pharmacy_verification',
      'admin_release_pharmacy_verification','admin_decide_pharmacy_verification',
      'prevent_pharmacy_verification_audit_change')
    and a.grantee=0 and a.privilege_type='EXECUTE'
), 'PUBLIC has no execute grant on every new RPC');
select ok(not exists (
  select 1 from pg_proc p join pg_namespace n on n.oid=p.pronamespace,
    lateral aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) a
  where n.nspname in ('public','private')
    and p.proname in ('add_pharmacy','update_pharmacy_details',
      'start_pharmacy_verification','submit_pharmacy_verification',
      'admin_list_pharmacy_queue','admin_claim_pharmacy_verification',
      'admin_release_pharmacy_verification','admin_decide_pharmacy_verification',
      'prevent_pharmacy_verification_audit_change')
    and a.grantee=(select oid from pg_roles where rolname='anon')
    and a.privilege_type='EXECUTE'
), 'anon has no execute grant on every new RPC');

set local role anon;
select throws_ok($$select public.add_pharmacy('صيدلية','أحمد محمد علي','أحمد محمد علي','L1',971,'عنوان اختبار طويل')$$,'42501',null,'Anon cannot add pharmacy');
select throws_ok($$select public.update_pharmacy_details(null,'صيدلية','أحمد محمد علي','أحمد محمد علي','L1',971,'عنوان اختبار طويل')$$,'42501',null,'Anon cannot update pharmacy');
select throws_ok($$select * from public.start_pharmacy_verification(null,'manager','national_id','أحمد محمد علي',true)$$,'42501',null,'Anon cannot start pharmacy verification');
select throws_ok($$select public.submit_pharmacy_verification(null)$$,'42501',null,'Anon cannot submit pharmacy verification');
select throws_ok($$select * from public.admin_list_pharmacy_queue()$$,'42501',null,'Anon cannot list pharmacy queue');
select throws_ok($$select * from public.admin_claim_pharmacy_verification(null)$$,'42501',null,'Anon cannot claim pharmacy request');
select throws_ok($$select public.admin_release_pharmacy_verification(null)$$,'42501',null,'Anon cannot release pharmacy request');
select throws_ok($$select public.admin_decide_pharmacy_verification(null,'approve',null)$$,'42501',null,'Anon cannot decide pharmacy request');

set local role authenticated;
set local "request.jwt.claims" to '{"sub":"71000000-0000-0000-0000-000000000001","role":"authenticated"}';
create temp table s7_pharmacy on commit drop as
select public.add_pharmacy('صيدلية النيل','أحمد محمد علي','محمود حسن علي','LIC-71',971,'عنوان صيدلية اختبار طويل') id;
select ok((select id is not null from s7_pharmacy),'add_pharmacy returns uuid');
select throws_ok($$select public.add_pharmacy('صيدلية النيل','أحمد محمد علي','محمود حسن علي','LIC-71',971,'عنوان صيدلية اختبار طويل')$$,null,'duplicate_pharmacy','Owner duplicate is stable');

create temp table s7_start on commit drop as select *
from public.start_pharmacy_verification((select id from s7_pharmacy),
  'manager','national_id','محمود حسن علي',true);
select is((select char_length(challenge_code) from s7_start),6,'Pharmacy challenge has six characters');
select is((select verification_attempt_count from public.profiles where id=(select auth.uid())),1,'Shared profile counter is consumed');

select throws_ok($$select submitted_data from public.pharmacy_verification_requests$$,'42501',null,'Client cannot select submitted_data');
select throws_ok($$select claimed_by from public.pharmacy_verification_requests$$,'42501',null,'Client cannot select claimed_by');
select throws_ok($$select claimed_at from public.pharmacy_verification_requests$$,'42501',null,'Client cannot select claimed_at');
select throws_ok($$select reviewed_by from public.pharmacy_verification_requests$$,'42501',null,'Client cannot select reviewed_by');
select throws_ok($$select reviewed_at from public.pharmacy_verification_requests$$,'42501',null,'Client cannot select reviewed_at');

select is(private.can_upload_verification_file('pharmacist-verification',
  '71000000-0000-0000-0000-000000000001/'||(select upload_batch_id from s7_start)||'/selfie.jpg'),false,'Pharmacy request rejects practitioner slot');
select is(private.can_upload_verification_file('pharmacist-verification',
  '71000000-0000-0000-0000-000000000001/'||(select upload_batch_id from s7_start)||'/id-front.jpg'),true,'Pharmacy request accepts pharmacy slot');

-- The same profile counter is consumed by practitioner and pharmacy requests.
select * from public.start_verification('syndicate_card','S7-971',971,
 (now() at time zone 'Africa/Cairo')::date+30,null,true,true);
select * from public.start_verification('syndicate_card','S7-971',971,
 (now() at time zone 'Africa/Cairo')::date+30,null,true,true);
select * from public.start_verification('syndicate_card','S7-971',971,
 (now() at time zone 'Africa/Cairo')::date+30,null,true,true);
create temp table s7_pract_current on commit drop as
select * from public.start_verification('syndicate_card','S7-971',971,
 (now() at time zone 'Africa/Cairo')::date+30,null,true,true);
select throws_ok($$select * from public.start_pharmacy_verification((select id from s7_pharmacy),'manager','national_id','محمود حسن علي',true,true)$$,null,'too_many_attempts','Practitioner generations exhaust the shared pharmacy limit');
select is(private.can_upload_verification_file('pharmacist-verification',
 '71000000-0000-0000-0000-000000000001/'||(select upload_batch_id from s7_pract_current)||'/id-front.jpg'),false,'Practitioner request rejects pharmacy slot');

set local role postgres;
insert into storage.objects(id,bucket_id,name,owner_id,metadata)
select extensions.gen_random_uuid(),'pharmacist-verification',
 '71000000-0000-0000-0000-000000000001/'||s.upload_batch_id||'/'||x.slot,
 '71000000-0000-0000-0000-000000000001','{"mimetype":"image/jpeg"}'::jsonb
from s7_start s cross join unnest(array['id-front.jpg','id-back.jpg','license.jpg','facade.jpg']) x(slot);
set local role authenticated;
select lives_ok($$select public.submit_pharmacy_verification((select request_id from s7_start))$$,'Owner submits pharmacy');
select throws_ok($$select public.update_pharmacy_details((select id from s7_pharmacy),'x','أحمد محمد علي','محمود حسن علي','L2',971,'عنوان صيدلية اختبار طويل')$$,null,'pharmacy_locked','Update denied while pending');
select throws_ok($$select * from public.admin_list_pharmacy_queue()$$,null,'forbidden','Ordinary authenticated user cannot list admin queue');

set local "request.jwt.claims" to '{"sub":"71000000-0000-0000-0000-000000000002","role":"authenticated"}';
select throws_ok($$select * from public.start_pharmacy_verification((select id from s7_pharmacy),'manager','national_id','محمود حسن علي',true)$$,null,'pharmacy_not_found','Another owner cannot start my pharmacy');
select throws_ok($$select public.submit_pharmacy_verification((select request_id from s7_start))$$,null,'pharmacy_not_found','Another owner cannot submit my pharmacy');
select throws_ok($$select public.update_pharmacy_details((select id from s7_pharmacy),'صيدلية أخرى','أحمد محمد علي','محمود حسن علي','L2',971,'عنوان صيدلية اختبار طويل')$$,null,'pharmacy_not_found','Another owner cannot update my pharmacy');

set local "request.jwt.claims" to '{"sub":"71000000-0000-0000-0000-000000000003","role":"authenticated","aal":"aal1"}';
select throws_ok($$select * from public.admin_list_pharmacy_queue()$$,null,'forbidden','Admin at aal1 cannot list queue');
set local "request.jwt.claims" to '{"sub":"71000000-0000-0000-0000-000000000003","role":"authenticated","aal":"aal2"}';
select is(private.can_admin_read_verification_file('pharmacist-verification',
 '71000000-0000-0000-0000-000000000001/'||(select upload_batch_id from s7_start)||'/id-front.jpg'),false,'Admin cannot read unclaimed request');
select lives_ok($$select * from public.admin_claim_pharmacy_verification((select request_id from s7_start))$$,'Admin claims request');
select is(private.can_admin_read_verification_file('pharmacist-verification',
 '71000000-0000-0000-0000-000000000001/'||(select upload_batch_id from s7_start)||'/id-front.jpg'),true,'Claiming admin can read request file');
select lives_ok($$select public.admin_release_pharmacy_verification((select request_id from s7_start))$$,'Admin releases request');
select lives_ok($$select * from public.admin_claim_pharmacy_verification((select request_id from s7_start))$$,'Admin reclaims request');
select lives_ok($$select public.admin_decide_pharmacy_verification((select request_id from s7_start),'needs_resubmission','document_unreadable')$$,'Admin requests resubmission');

set local "request.jwt.claims" to '{"sub":"71000000-0000-0000-0000-000000000001","role":"authenticated"}';
select lives_ok($$select public.update_pharmacy_details((select id from s7_pharmacy),'صيدلية النيل الجديدة','أحمد محمد علي','محمود حسن علي','LIC-72',971,'عنوان صيدلية اختبار طويل')$$,'Update allowed after needs_resubmission');

-- A competing verified license is detected only when approval is attempted.
set local role postgres;
insert into public.pharmacies(owner_id,name,license_holder_name,manager_name,
 license_number,governorate_id,address,status) values(
 '71000000-0000-0000-0000-000000000004','صيدلية مرخصة','أحمد محمد علي',
 'محمود حسن علي','LIC-72',971,'عنوان صيدلية مرخصة طويل','verified');
update public.pharmacies set status='pending' where id=(select id from s7_pharmacy);
update public.pharmacy_verification_requests set status='pending',submitted_at=now(),
 submitted_data=jsonb_build_object('pharmacy_name','صيدلية النيل الجديدة',
 'license_holder_name','أحمد محمد علي','manager_name','محمود حسن علي',
 'license_number','LIC-72','governorate_id',971,
 'address','عنوان صيدلية اختبار طويل','applicant_full_name','محمود حسن علي')
where id=(select request_id from s7_start);
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"71000000-0000-0000-0000-000000000003","role":"authenticated","aal":"aal2"}';
select lives_ok($$select * from public.admin_claim_pharmacy_verification((select request_id from s7_start))$$,'Admin claims license-conflict request');
select throws_ok($$select public.admin_decide_pharmacy_verification((select request_id from s7_start),'approve',null)$$,null,'license_taken','Approval maps verified-license collision');
select lives_ok($$select public.admin_decide_pharmacy_verification((select request_id from s7_start),'reject','license_mismatch')$$,'Admin can reject after failed approval');
set local role postgres;
select is((select status from public.pharmacy_verification_requests where id=(select request_id from s7_start)),'rejected','Rejection closes pharmacy request');
select is((select count(*)::integer from public.pharmacy_verification_audit where request_id=(select request_id from s7_start) and action='rejected'),1,'Rejection is audited');

-- A bounded purge call gives one slot to each request type when both exist.
insert into public.pharmacies(id,owner_id,name,license_holder_name,manager_name,
 license_number,governorate_id,address,status) values(
 '74000000-0000-0000-0000-000000000001','71000000-0000-0000-0000-000000000002',
 'صيدلية حذف','أحمد محمد علي','محمود حسن علي','PURGE-7',971,
 'عنوان صيدلية حذف طويل','rejected');
insert into public.pharmacy_verification_requests(id,pharmacy_id,user_id,
 applicant_relation,applicant_id_type,applicant_full_name,status,upload_batch_id,
 challenge_code,challenge_expires_at,consented_at,reviewed_at) values(
 '74000000-0000-0000-0000-000000000002','74000000-0000-0000-0000-000000000001',
 '71000000-0000-0000-0000-000000000002','manager','national_id','محمود حسن علي',
 'rejected','74000000-0000-0000-0000-000000000003','ABC741',now(),now(),now());
insert into public.verification_requests(id,user_id,kind,document_type,status,
 upload_batch_id,challenge_code,challenge_expires_at,consented_at,reviewed_at)
values('74000000-0000-0000-0000-000000000004',
 '71000000-0000-0000-0000-000000000002','intern','intern_card','rejected',
 '74000000-0000-0000-0000-000000000005','ABC742',now(),now(),now());
set local role service_role;
select is(public.mark_verification_files_purged(2),2,'Purge limit is shared across both request tables');
set local role postgres;
select ok((select files_deleted_at is not null from public.pharmacy_verification_requests where id='74000000-0000-0000-0000-000000000002'),'Pharmacy request receives purge capacity');
select ok((select files_deleted_at is not null from public.verification_requests where id='74000000-0000-0000-0000-000000000004'),'Practitioner request receives purge capacity');

select * from finish();
rollback;
