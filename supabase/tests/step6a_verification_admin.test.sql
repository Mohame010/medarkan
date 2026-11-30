-- Step 6a pgTAP. Runs inside a rollback transaction when a local DB is available.
begin;
select * from no_plan();

insert into auth.users(id,email) values
 ('61000000-0000-0000-0000-000000000001','step6a-admin1@example.com'),
 ('61000000-0000-0000-0000-000000000002','step6a-admin2@example.com'),
 ('61000000-0000-0000-0000-000000000003','step6a-user1@example.com'),
 ('61000000-0000-0000-0000-000000000004','step6a-user2@example.com')
on conflict(id) do nothing;
insert into public.admin_users(user_id) values
 ('61000000-0000-0000-0000-000000000001'),
 ('61000000-0000-0000-0000-000000000002')
on conflict do nothing;
insert into public.syndicate_branches(id,name_ar,name_en,is_active)
overriding system value values (906,'اختبار 6a','Step 6a',true)
on conflict(id) do nothing;
insert into storage.buckets(id,name,public) values
 ('step6a-other','step6a-other',false)
on conflict(id) do nothing;
insert into public.verification_requests(
 id,user_id,kind,document_type,status,registration_number,branch_id,
 claimed_expiry_date,upload_batch_id,challenge_code,challenge_expires_at,
 consented_at,submitted_at,submitted_full_name
) values
 ('62000000-0000-0000-0000-000000000001','61000000-0000-0000-0000-000000000003',
  'pharmacist','syndicate_card','pending','ABC123',906,current_date+30,
  '63000000-0000-0000-0000-000000000001','ABC234',now()+interval '1 hour',now(),now()-interval '2 hours','Test User One'),
 ('62000000-0000-0000-0000-000000000002','61000000-0000-0000-0000-000000000004',
  'pharmacist','syndicate_card','pending','ABC123',906,current_date+30,
  '63000000-0000-0000-0000-000000000002','ABC235',now()+interval '1 hour',now(),now()-interval '1 hour','Test User Two');
insert into public.verification_requests(
 id,user_id,kind,document_type,status,registration_number,branch_id,
 claimed_expiry_date,upload_batch_id,challenge_code,challenge_expires_at,
 consented_at,submitted_at
) values
 ('62000000-0000-0000-0000-000000000003','61000000-0000-0000-0000-000000000001',
  'intern','intern_card','pending',null,null,current_date+30,
  '63000000-0000-0000-0000-000000000003','ABC236',now()+interval '1 hour',now(),now());
insert into storage.objects(id,bucket_id,name,owner_id)
values
 (extensions.gen_random_uuid(),'pharmacist-verification',
  '61000000-0000-0000-0000-000000000003/63000000-0000-0000-0000-000000000001/selfie.jpg',
  '61000000-0000-0000-0000-000000000003'),
 (extensions.gen_random_uuid(),'pharmacist-verification',
  '61000000-0000-0000-0000-000000000003/63000000-0000-0000-0000-000000000099/selfie.jpg',
  '61000000-0000-0000-0000-000000000003'),
 (extensions.gen_random_uuid(),'pharmacist-verification',
  '61000000-0000-0000-0000-000000000004/63000000-0000-0000-0000-000000000002/selfie.jpg',
  '61000000-0000-0000-0000-000000000004'),
 (extensions.gen_random_uuid(),'step6a-other',
  '61000000-0000-0000-0000-000000000003/63000000-0000-0000-0000-000000000001/selfie.jpg',
  '61000000-0000-0000-0000-000000000003');
update public.profiles set verification_status='pending'
where id in ('61000000-0000-0000-0000-000000000003','61000000-0000-0000-0000-000000000004');

set local role anon;
select throws_ok($$select public.admin_claim_verification('62000000-0000-0000-0000-000000000001')$$,'42501',null,'Anon cannot claim');
select throws_ok($$select * from public.list_purgeable_verification_files()$$,'42501',null,'Anon cannot list purge files');
select throws_ok($$select public.mark_verification_files_purged(1)$$,'42501',null,'Anon cannot mark purge');
select throws_ok($$select * from public.verified_credentials$$,'42501',null,'Anon cannot read credentials');
select throws_ok($$select * from public.verification_audit$$,'42501',null,'Anon cannot read audit');

set local role authenticated;
set local "request.jwt.claims" to '{"sub":"61000000-0000-0000-0000-000000000003","role":"authenticated","aal":"aal2"}';
select is((select is_admin from public.get_my_admin_status()),false,'Ordinary user is not admin');
select throws_ok($$select * from public.admin_list_verification_queue()$$,'P0001','forbidden','Ordinary user cannot list');
select throws_ok($$select * from public.admin_claim_verification('62000000-0000-0000-0000-000000000001')$$,'P0001','forbidden','Ordinary user cannot claim');
select throws_ok($$select public.admin_release_verification('62000000-0000-0000-0000-000000000001')$$,'P0001','forbidden','Ordinary user cannot release');
select throws_ok($$select public.admin_decide_verification('62000000-0000-0000-0000-000000000001','approve',null)$$,'P0001','forbidden','Ordinary user cannot decide');
select throws_ok($$select * from public.list_purgeable_verification_files()$$,'42501',null,'Authenticated cannot list purge files');
select throws_ok($$select public.mark_verification_files_purged(1)$$,'42501',null,'Authenticated cannot mark purge');
select throws_ok($$select claimed_by from public.verification_requests$$,'42501',null,'Claim identity is server only');
select throws_ok($$select reviewed_by from public.verification_requests$$,'42501',null,'Reviewer identity is server only');
select lives_ok($$select reason_code from public.verification_requests$$,'Owner can read reason code column');
select throws_ok($$insert into public.verified_credentials(user_id,kind,expires_on,verified_at,verified_by,request_id) values ((select auth.uid()),'intern',current_date,now(),(select auth.uid()),'62000000-0000-0000-0000-000000000001')$$,'42501',null,'Client cannot write credential');
select throws_ok($$select * from public.verification_audit$$,'42501',null,'Client cannot read audit');
select throws_ok($$update public.verification_audit set action='released' where false$$,'42501',null,'Client cannot update audit');
select is((select count(*)::integer from storage.objects where bucket_id='pharmacist-verification'),0,'Normal user cannot read any verification object, including own pending and other users files');
select is((select count(*)::integer from storage.objects where bucket_id='step6a-other'),0,'Authenticated user cannot read another bucket');

set local "request.jwt.claims" to '{"sub":"61000000-0000-0000-0000-000000000001","role":"authenticated","aal":"aal1"}';
select is((select is_admin from public.get_my_admin_status()),true,'Admin membership visible at aal1');
select is((select is_aal2 from public.get_my_admin_status()),false,'AAL1 reported');
select throws_ok($$select * from public.admin_list_verification_queue()$$,'P0001','forbidden','AAL1 cannot list');
select throws_ok($$select * from public.admin_claim_verification('62000000-0000-0000-0000-000000000001')$$,'P0001','forbidden','AAL1 cannot claim');
select throws_ok($$select public.admin_release_verification('62000000-0000-0000-0000-000000000001')$$,'P0001','forbidden','AAL1 cannot release');
select throws_ok($$select public.admin_decide_verification('62000000-0000-0000-0000-000000000001','approve',null)$$,'P0001','forbidden','AAL1 cannot decide');

set local "request.jwt.claims" to '{"sub":"61000000-0000-0000-0000-000000000001","role":"authenticated","aal":"aal2"}';
select is((select is_aal2 from public.get_my_admin_status()),true,'AAL2 reported');
select throws_ok($$select * from public.admin_claim_verification('62000000-0000-0000-0000-000000000003')$$,'P0001','cannot_review_own','Admin cannot claim own request');
select is((select duplicate_claims_count from public.admin_list_verification_queue() where request_id='62000000-0000-0000-0000-000000000001'),1::bigint,'Queue counts other-user pending claim');
select is((select count(*)::integer from public.admin_list_verification_queue(0)),1,'Queue lower limit clamps to one');
select is((select number_already_verified from public.admin_list_verification_queue() where request_id='62000000-0000-0000-0000-000000000001'),false,'No credential conflict yet');
select lives_ok($$select * from public.admin_claim_verification('62000000-0000-0000-0000-000000000001')$$,'Admin claims request');
select is(private.can_admin_read_verification_file('pharmacist-verification','61000000-0000-0000-0000-000000000003/63000000-0000-0000-0000-000000000001/selfie.jpg'),true,'Claimed admin can read matching file');
select is(private.can_admin_read_verification_file('pharmacist-verification','61000000-0000-0000-0000-000000000003/63000000-0000-0000-0000-000000000099/selfie.jpg'),false,'Admin cannot read old batch');
select is(private.can_admin_read_verification_file('pharmacist-verification','61000000-0000-0000-0000-000000000004/63000000-0000-0000-0000-000000000002/selfie.jpg'),false,'Admin cannot read unclaimed request');
select is(private.can_upload_verification_file('pharmacist-verification','61000000-0000-0000-0000-000000000003/63000000-0000-0000-0000-000000000001/selfie.jpg'),false,'Own-draft fallback cannot expose another user');
select is((select count(*)::integer from storage.objects where name='61000000-0000-0000-0000-000000000003/63000000-0000-0000-0000-000000000001/selfie.jpg'),1,'RLS allows claimed admin file');
select is((select count(*)::integer from storage.objects where bucket_id='pharmacist-verification' and name='61000000-0000-0000-0000-000000000004/63000000-0000-0000-0000-000000000002/selfie.jpg'),0,'RLS hides unclaimed users file from admin');
select is((select count(*)::integer from storage.objects where bucket_id='step6a-other'),0,'Admin claim grants no read in another bucket');
select throws_ok($$select public.admin_decide_verification('62000000-0000-0000-0000-000000000001','approve','other')$$,'P0001','invalid_reason','Approval cannot have reason');
select throws_ok($$select public.admin_decide_verification('62000000-0000-0000-0000-000000000001','reject',null)$$,'P0001','invalid_reason','Rejection needs reason');
select throws_ok($$select public.admin_decide_verification('62000000-0000-0000-0000-000000000001','reject','unlisted')$$,'P0001','invalid_reason','Unlisted reason rejected');
select throws_ok($$select public.admin_decide_verification('62000000-0000-0000-0000-000000000001','bad',null)$$,'P0001','invalid_decision','Decision validated');
set local role postgres;
update public.verification_requests set claimed_expiry_date=current_date-1
  where id='62000000-0000-0000-0000-000000000001';
set local role authenticated;
select throws_ok($$select public.admin_decide_verification('62000000-0000-0000-0000-000000000001','approve',null)$$,'P0001','invalid_expiry','Expired claim cannot be approved');
set local role postgres;
update public.verification_requests set claimed_expiry_date=current_date+30,
  registration_number=null where id='62000000-0000-0000-0000-000000000001';
set local role authenticated;
select throws_ok($$select public.admin_decide_verification('62000000-0000-0000-0000-000000000001','approve',null)$$,'P0001','invalid_state','Pharmacist number is required');
set local role postgres;
update public.verification_requests set registration_number='ABC123'
  where id='62000000-0000-0000-0000-000000000001';
set local role authenticated;
select lives_ok($$select public.admin_release_verification('62000000-0000-0000-0000-000000000001')$$,'Current claimer can release');
select lives_ok($$select * from public.admin_claim_verification('62000000-0000-0000-0000-000000000001')$$,'Request can be reclaimed');

set local "request.jwt.claims" to '{"sub":"61000000-0000-0000-0000-000000000002","role":"authenticated","aal":"aal2"}';
select throws_ok($$select * from public.admin_claim_verification('62000000-0000-0000-0000-000000000001')$$,'P0001','already_claimed','Active lease prevents claim');
select throws_ok($$select public.admin_decide_verification('62000000-0000-0000-0000-000000000001','approve',null)$$,'P0001','not_claimed_by_you','Decision requires own lease');
select is(private.can_admin_read_verification_file('pharmacist-verification','61000000-0000-0000-0000-000000000003/63000000-0000-0000-0000-000000000001/selfie.jpg'),false,'Other admin cannot read claimed file');
select is((select count(*)::integer from storage.objects where name='61000000-0000-0000-0000-000000000003/63000000-0000-0000-0000-000000000001/selfie.jpg'),0,'RLS hides another admin claimed file');
set local role postgres;
update public.verification_requests set claimed_at=now()-interval '21 minutes' where id='62000000-0000-0000-0000-000000000001';
delete from storage.objects where bucket_id='pharmacist-verification'
  and name='61000000-0000-0000-0000-000000000004/63000000-0000-0000-0000-000000000002/selfie.jpg';
set local role authenticated;
select lives_ok($$select * from public.admin_claim_verification('62000000-0000-0000-0000-000000000001')$$,'Stale lease can be taken');
select lives_ok($$select public.admin_decide_verification('62000000-0000-0000-0000-000000000001','approve',null)$$,'Approve claimed request');
set local role postgres;
select is((select status from public.verification_requests where id='62000000-0000-0000-0000-000000000001'),'approved','Approval closes request');
select is((select verification_status from public.profiles where id='61000000-0000-0000-0000-000000000003'),'verified','Approval verifies profile');
select is((select registration_number from public.verified_credentials where user_id='61000000-0000-0000-0000-000000000003'),'ABC123','Credential created');
select is((select count(*)::integer from public.verification_audit where request_id='62000000-0000-0000-0000-000000000001' and action='approved'),1,'Approval audited');
set local role authenticated;
select is((select count(*)::integer from public.verified_credentials),0,'Other user cannot read credential');
select is((select number_already_verified from public.admin_list_verification_queue() where request_id='62000000-0000-0000-0000-000000000002'),true,'Queue flags verified number');
select lives_ok($$select * from public.admin_claim_verification('62000000-0000-0000-0000-000000000002')$$,'Claim second request');
select throws_ok($$select public.admin_decide_verification('62000000-0000-0000-0000-000000000002','approve',null)$$,'P0001','registration_number_taken','Duplicate verified number rejected');
select lives_ok($$select public.admin_decide_verification('62000000-0000-0000-0000-000000000002','reject','number_mismatch')$$,'Reject with reason');
set local role postgres;
select is((select verification_status from public.profiles where id='61000000-0000-0000-0000-000000000004'),'rejected','Reject changes profile');
select is((select count(*)::integer from public.verification_audit where action='rejected' and reason_code='number_mismatch'),1,'Reject audited');

-- The second admin may review the first admin's own submitted request.
set local role authenticated;
select lives_ok($$select * from public.admin_claim_verification('62000000-0000-0000-0000-000000000003')$$,'Other admin claims admin request');
set local role postgres;
update public.verification_requests set claimed_by='61000000-0000-0000-0000-000000000001'
  where id='62000000-0000-0000-0000-000000000003';
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"61000000-0000-0000-0000-000000000001","role":"authenticated","aal":"aal2"}';
select throws_ok($$select public.admin_decide_verification('62000000-0000-0000-0000-000000000003','approve',null)$$,'P0001','cannot_review_own','Admin cannot decide own request');
set local role postgres;
update public.verification_requests set claimed_by='61000000-0000-0000-0000-000000000002'
  where id='62000000-0000-0000-0000-000000000003';
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"61000000-0000-0000-0000-000000000002","role":"authenticated","aal":"aal2"}';
select lives_ok($$select public.admin_decide_verification('62000000-0000-0000-0000-000000000003','needs_resubmission','document_unreadable')$$,'Resubmission succeeds');
set local role postgres;
select is((select verification_status from public.profiles where id='61000000-0000-0000-0000-000000000001'),'unverified','Resubmission releases name lock');
select is((select reason_code from public.verification_requests where id='62000000-0000-0000-0000-000000000003'),'document_unreadable','Resubmission reason recorded');
select is((select count(*)::integer from public.verification_audit where action='needs_resubmission'),1,'Resubmission audited');

insert into public.verification_requests(
 id,user_id,kind,document_type,status,upload_batch_id,challenge_code,
 challenge_expires_at,consented_at
) values
 ('62000000-0000-0000-0000-000000000004','61000000-0000-0000-0000-000000000004',
  'intern','intern_card','draft','63000000-0000-0000-0000-000000000004',
  'ABC237',now()+interval '5 minutes',now()),
 ('62000000-0000-0000-0000-000000000005','61000000-0000-0000-0000-000000000003',
  'intern','intern_card','draft','63000000-0000-0000-0000-000000000005',
  'ABC238',now()-interval '2 hours',now());
insert into storage.objects(id,bucket_id,name,owner_id) values
 (extensions.gen_random_uuid(),'pharmacist-verification',
  '61000000-0000-0000-0000-000000000004/63000000-0000-0000-0000-000000000004/selfie.jpg',
  '61000000-0000-0000-0000-000000000004'),
 (extensions.gen_random_uuid(),'pharmacist-verification',
  '61000000-0000-0000-0000-000000000003/63000000-0000-0000-0000-000000000005/selfie.jpg',
  '61000000-0000-0000-0000-000000000003'),
 (extensions.gen_random_uuid(),'pharmacist-verification','malformed/path.jpg',null);

set local role service_role;
select lives_ok($$select * from public.list_purgeable_verification_files(10)$$,'Service role can list purge files');
select is((select count(*)::integer from public.list_purgeable_verification_files(10)
  where list_purgeable_verification_files like '%000000000099/selfie.jpg'),1,'Old batch is purgeable');
select is((select count(*)::integer from public.list_purgeable_verification_files(10)
  where list_purgeable_verification_files like '%000000000004/selfie.jpg'),0,'Fresh draft is kept');
select is((select count(*)::integer from public.list_purgeable_verification_files(10)
  where list_purgeable_verification_files like '%000000000005/selfie.jpg'),1,'Expired draft is purgeable');
select is((select count(*)::integer from public.list_purgeable_verification_files(10)
  where list_purgeable_verification_files='malformed/path.jpg'),1,'Malformed path is purgeable');
select is(public.mark_verification_files_purged(1),1,'Limit one processes one closed request');
select is((select count(*)::integer from public.verification_audit where action='files_purged'),1,'First bounded call writes one audit row');
select is(public.mark_verification_files_purged(500),1,'Next call marks remaining empty closed request');
set local role postgres;
select is((select files_deleted_at is null from public.verification_requests
  where id='62000000-0000-0000-0000-000000000001'),true,'Closed request with object is not marked');
delete from storage.objects where bucket_id='pharmacist-verification'
  and name='61000000-0000-0000-0000-000000000003/63000000-0000-0000-0000-000000000001/selfie.jpg';
set local role service_role;
select is(public.mark_verification_files_purged(),1,'Service marks after exact batch is empty');
set local role postgres;
select is((select count(*)::integer from public.verification_requests where files_deleted_at is not null and id in ('62000000-0000-0000-0000-000000000001','62000000-0000-0000-0000-000000000002','62000000-0000-0000-0000-000000000003')),3,'Closed requests marked after objects absent');
select is((select count(*)::integer from public.verification_requests where files_deleted_at is not null and status='draft'),0,'Drafts never marked');
select is((select count(*)::integer from public.verification_audit where action='files_purged'),3,'Purge marking audited');
update public.verification_requests
  set status='draft', upload_batch_id='63000000-0000-0000-0000-000000000006',
      files_deleted_at=now()-interval '2 minutes'
  where id='62000000-0000-0000-0000-000000000003';
update public.verification_requests
  set status='needs_resubmission', reviewed_at=now()-interval '1 minute'
  where id='62000000-0000-0000-0000-000000000003';
set local role service_role;
select is(public.mark_verification_files_purged(0),1,'Lower-clamped limit re-marks reused request with newer review');
set local role postgres;
select is((select count(*)::integer from public.verification_audit
  where request_id='62000000-0000-0000-0000-000000000003' and action='files_purged'),2,'Reused request receives second purge audit row');
select * from finish();
rollback;
