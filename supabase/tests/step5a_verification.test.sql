-- pgTAP tests for Step 5a practitioner verification.
-- Execution: supabase test db

begin;
select * from no_plan();

insert into auth.users (id, email)
values
  ('11111111-1111-1111-1111-111111111111', 'step5a-user1@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'step5a-user2@example.com')
on conflict (id) do nothing;

update public.profiles
set full_name = case when id = '11111111-1111-1111-1111-111111111111'
                     then 'اختبار صيدلي أول'
                     else 'اختبار متدرب ثان' end
where id in (
  '11111111-1111-1111-1111-111111111111',
  '22222222-2222-2222-2222-222222222222'
);

insert into public.user_roles (user_id, role)
values
  ('11111111-1111-1111-1111-111111111111', 'pharmacist'),
  ('22222222-2222-2222-2222-222222222222', 'intern')
on conflict do nothing;

insert into public.syndicate_branches (id, name_ar, name_en, is_active)
overriding system value
values (901, 'فرع اختبار 5a', 'Step 5a Test Branch', true)
on conflict (id) do update set is_active = true;

set local role anon;
select throws_ok(
  $$ select count(*) from public.verification_requests $$,
  '42501', null,
  'Anon cannot read verification requests'
);
select throws_ok(
  $$ select public.start_verification('syndicate_card', 'ABC-123', 901, (now() at time zone 'Africa/Cairo')::date + 30, null, true) $$,
  '42501', null,
  'Anon cannot execute start_verification'
);

set local role authenticated;
set local "request.jwt.claims" to '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}';

select lives_ok(
  $$ select id from public.verification_requests $$,
  'Authenticated client can select the granted id column'
);
select throws_ok(
  $$ insert into public.verification_requests (user_id, kind, document_type, upload_batch_id, challenge_code, challenge_expires_at, consented_at) values ((select auth.uid()), 'pharmacist', 'syndicate_card', extensions.gen_random_uuid(), 'ABC234', now() + interval '30 minutes', now()) $$,
  '42501', null,
  'Client cannot insert verification requests directly'
);
select throws_ok(
  $$ select submitted_full_name from public.verification_requests $$,
  '42501', null,
  'Client cannot select submitted_full_name'
);
select throws_ok(
  $$ update public.profiles set verification_attempt_count = 9 where id = (select auth.uid()) $$,
  '42501', null,
  'Client cannot update the verification attempt counter'
);

create temp table step5a_first_start on commit drop as
select * from public.start_verification(
  'syndicate_card', '  abc - 123 ', 901,
  (now() at time zone 'Africa/Cairo')::date + 30,
  null, true
);

select results_eq(
  $$ select count(*)::integer from step5a_first_start $$,
  $$ values (1::integer) $$,
  'A pharmacist can start a valid verification request'
);
select results_eq(
  $$ select length(challenge_code)::integer from step5a_first_start $$,
  $$ values (6::integer) $$,
  'Challenge code has six characters'
);
select results_eq(
  $$ select registration_number from public.verification_requests where user_id = (select auth.uid()) $$,
  $$ values ('ABC-123'::text) $$,
  'Registration number is normalized'
);

create temp table step5a_resume on commit drop as
select * from public.start_verification(
  'syndicate_card', 'ABC-123', 901,
  (now() at time zone 'Africa/Cairo')::date + 30,
  null, true, false
);
select results_eq(
  $$ select count(*)::integer from step5a_resume r join step5a_first_start f on r.request_id = f.request_id and r.challenge_code = f.challenge_code and r.upload_batch_id = f.upload_batch_id $$,
  $$ values (1::integer) $$,
  'Unexpired draft resume returns the same request, code, and batch'
);
select results_eq(
  $$ select verification_attempt_count from public.profiles where id = (select auth.uid()) $$,
  $$ values (1) $$,
  'Resuming an unexpired draft does not count an attempt'
);

set local "request.jwt.claims" to '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}';
create temp table step5a_intern_start on commit drop as
select * from public.start_verification(
  'intern_card', null, null, null,
  extract(year from (now() at time zone 'Africa/Cairo'))::integer + 1,
  true
);
select is(
  private.can_upload_verification_file(
    'pharmacist-verification',
    '22222222-2222-2222-2222-222222222222/' ||
      (select upload_batch_id::text from step5a_intern_start) || '/card-front.jpg'
  ),
  true,
  'Own draft batch and allowed slot pass the Storage helper'
);
select is(
  private.can_upload_verification_file(
    'pharmacist-verification',
    '11111111-1111-1111-1111-111111111111/' ||
      (select upload_batch_id::text from step5a_intern_start) || '/card-front.jpg'
  ),
  false,
  'Another user folder fails the Storage helper'
);
select results_eq(
  $$ select claimed_expiry_date from public.verification_requests where id = (select request_id from step5a_intern_start) $$,
  $$ values (make_date(extract(year from (now() at time zone 'Africa/Cairo'))::integer + 1, 12, 31)) $$,
  'Intern expiry year is stored as December 31'
);

insert into storage.objects (id, bucket_id, name, owner_id, metadata)
select extensions.gen_random_uuid(), 'pharmacist-verification',
  '22222222-2222-2222-2222-222222222222/' || upload_batch_id::text || '/' || slot,
  '22222222-2222-2222-2222-222222222222'::uuid,
  '{"mimetype":"image/jpeg"}'::jsonb
from step5a_intern_start
cross join unnest(array['card-front.jpg', 'card-back.jpg', 'selfie.jpg']) as slots(slot);

select lives_ok(
  $$ select public.submit_verification((select request_id from step5a_intern_start)) $$,
  'Valid intern files can be submitted'
);
select results_eq(
  $$ select status from public.verification_requests where id = (select request_id from step5a_intern_start) $$,
  $$ values ('pending'::text) $$,
  'Submission changes the request to pending'
);
select results_eq(
  $$ select verification_status from public.profiles where id = '22222222-2222-2222-2222-222222222222' $$,
  $$ values ('pending'::text) $$,
  'Submission changes the profile verification status to pending'
);
select results_eq(
  $$ select submitted_full_name from public.verification_requests where id = (select request_id from step5a_intern_start) $$,
  $$ values ('اختبار متدرب ثان'::text) $$,
  'Submission snapshots the profile full name'
);
select throws_ok(
  $$ select public.submit_verification((select request_id from step5a_intern_start)) $$,
  null, 'invalid_state', 'A pending request cannot be submitted twice'
);

set local "request.jwt.claims" to '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}';

select throws_ok(
  $$ select public.start_verification('unknown_document', 'ABC-123', 901, (now() at time zone 'Africa/Cairo')::date + 30, null, true) $$,
  null, 'invalid_document_type', 'Unknown document type is rejected'
);
select throws_ok(
  $$ select public.start_verification('syndicate_card', 'ABC-123', 999, (now() at time zone 'Africa/Cairo')::date + 30, null, true) $$,
  null, 'unknown_reference', 'Inactive or unknown branch is rejected'
);
select throws_ok(
  $$ select public.start_verification('syndicate_card', 'ABC-123', 901, (now() at time zone 'Africa/Cairo')::date - 1, null, true) $$,
  null, 'invalid_expiry', 'Past expiry date is rejected'
);
select throws_ok(
  $$ select public.submit_verification((select request_id from step5a_intern_start)) $$,
  null, 'request_not_found', 'A user cannot submit another user request'
);

set local role postgres;
update public.verification_requests
set status = 'rejected'
where user_id = '11111111-1111-1111-1111-111111111111';
set local role authenticated;
create temp table step5a_new_start on commit drop as
select * from public.start_verification(
  'syndicate_card', 'ABC-123', 901,
  (now() at time zone 'Africa/Cairo')::date + 30,
  null, true
);
select results_eq(
  $$ select count(*)::integer from step5a_new_start $$,
  $$ values (1::integer) $$,
  'A user whose previous request was rejected can start a new request'
);

set local role postgres;
update public.verification_requests
set status = 'pending'
where user_id = '11111111-1111-1111-1111-111111111111';
set local role authenticated;
select throws_ok(
  $$ select public.start_verification('syndicate_card', 'ABC-123', 901, (now() at time zone 'Africa/Cairo')::date + 30, null, true) $$,
  null,
  'request_pending',
  'Pending request blocks a new start'
);

set local role postgres;
update public.verification_requests
set status = 'draft', challenge_expires_at = now() - interval '1 minute'
where user_id = '11111111-1111-1111-1111-111111111111'
  and status = 'pending';
set local role authenticated;
select lives_ok(
  $$ select public.start_verification('syndicate_card', 'ABC-123', 901, (now() at time zone 'Africa/Cairo')::date + 30, null, true) $$,
  'An expired draft generates a fresh challenge'
);

select throws_ok(
  $$ select public.start_verification('syndicate_card', null, 901, (now() at time zone 'Africa/Cairo')::date + 30, null, true) $$,
  null, 'invalid_registration_number', 'Pharmacist registration number is required'
);
select throws_ok(
  $$ select public.start_verification('intern_card', null, null, null, extract(year from (now() at time zone 'Africa/Cairo'))::integer + 1, true) $$,
  null, 'wrong_role', 'Pharmacist cannot start an intern document request'
);
select throws_ok(
  $$ select public.start_verification('syndicate_card', 'ABC-123', 901, (now() at time zone 'Africa/Cairo')::date + 30, null, false) $$,
  null, 'consent_required', 'Consent is required'
);

set local role postgres;
update public.verification_requests
set status = 'draft', challenge_expires_at = now() + interval '30 minutes'
where user_id = '11111111-1111-1111-1111-111111111111'
  and status <> 'rejected';
update public.profiles
set verification_attempt_count = 0,
    verification_attempt_window_started_at = now()
where id = '11111111-1111-1111-1111-111111111111';
set local role authenticated;

select public.start_verification('syndicate_card', 'ABC-123', 901, (now() at time zone 'Africa/Cairo')::date + 30, null, true, true);
select public.start_verification('syndicate_card', 'ABC-123', 901, (now() at time zone 'Africa/Cairo')::date + 30, null, true, true);
select public.start_verification('syndicate_card', 'ABC-123', 901, (now() at time zone 'Africa/Cairo')::date + 30, null, true, true);
select public.start_verification('syndicate_card', 'ABC-123', 901, (now() at time zone 'Africa/Cairo')::date + 30, null, true, true);
select public.start_verification('syndicate_card', 'ABC-123', 901, (now() at time zone 'Africa/Cairo')::date + 30, null, true, true);
select throws_ok(
  $$ select public.start_verification('syndicate_card', 'ABC-123', 901, (now() at time zone 'Africa/Cairo')::date + 30, null, true, true) $$,
  null, 'too_many_attempts', 'Sixth actual generation is rate limited'
);

set local role postgres;
update public.profiles
set verification_attempt_count = 0,
    verification_attempt_window_started_at = now();
update public.verification_requests
set status = 'draft', challenge_expires_at = now() + interval '30 minutes';
set local role authenticated;

select throws_ok(
  $$ select public.submit_verification((select request_id from step5a_new_start)) $$,
  null, 'missing_files', 'Submission fails when required files are missing'
);

set local role postgres;
update public.verification_requests
set challenge_expires_at = now() - interval '1 minute'
where user_id = '11111111-1111-1111-1111-111111111111'
  and status = 'draft';
set local role authenticated;
select throws_ok(
  $$ select public.submit_verification((select request_id from step5a_new_start)) $$,
  null, 'challenge_expired', 'Submission fails after challenge expiry'
);

select throws_ok(
  $$ update storage.objects set name = 'other/path.jpg' where false $$,
  '42501', null,
  'Authenticated clients cannot update verification objects'
);

rollback;
