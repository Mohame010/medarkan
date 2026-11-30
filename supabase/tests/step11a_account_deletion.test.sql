-- pgTAP tests for Step 11a hard account deletion.
-- Execution: supabase test db

begin;
select * from no_plan();

select ok(c.relrowsecurity, 'Deletion attempt table has RLS enabled')
from pg_catalog.pg_class as c
join pg_catalog.pg_namespace as n on n.oid = c.relnamespace
where n.nspname = 'private' and c.relname = 'account_deletion_attempts';

select ok(not has_table_privilege(
  'authenticated', 'private.account_deletion_attempts', 'select,insert,update,delete'
), 'Authenticated cannot access deletion attempt state');
select ok(not has_table_privilege(
  'anon', 'private.account_deletion_attempts', 'select,insert,update,delete'
), 'Anon cannot access deletion attempt state');

select ok(not has_function_privilege(
  'authenticated',
  'public.reserve_account_deletion(uuid,uuid,timestamptz,text)', 'execute'
), 'Authenticated cannot reserve privileged deletion work directly');
select ok(not has_function_privilege(
  'anon',
  'public.list_account_storage_objects(uuid,text,integer)', 'execute'
), 'Anon cannot list account Storage objects');
select ok(has_function_privilege(
  'service_role',
  'public.reserve_account_deletion(uuid,uuid,timestamptz,text)', 'execute'
), 'Service role can reserve account deletion');

select results_eq(
  $$
    select c.confdeltype
    from pg_catalog.pg_constraint as c
    join pg_catalog.pg_class as t on t.oid = c.conrelid
    join pg_catalog.pg_namespace as n on n.oid = t.relnamespace
    where n.nspname = 'public'
      and c.conname in (
        'verification_requests_reviewed_by_fkey',
        'verification_requests_claimed_by_fkey',
        'pharmacy_verification_requests_claimed_by_fkey',
        'pharmacy_verification_requests_reviewed_by_fkey'
      )
    order by c.conname
  $$,
  $$ values ('n'::"char"), ('n'::"char"), ('n'::"char"), ('n'::"char") $$,
  'All reviewer and claimer foreign keys use ON DELETE SET NULL'
);

insert into auth.users (id, email, phone) values
  ('b0000000-0000-4000-8000-000000000001', 'owner-step11a@example.invalid', '+201000000001'),
  ('b0000000-0000-4000-8000-000000000002', 'applicant-step11a@example.invalid', '+201000000002'),
  ('b0000000-0000-4000-8000-000000000003', 'other-step11a@example.invalid', '+201000000003'),
  ('b0000000-0000-4000-8000-000000000004', 'admin-step11a@example.invalid', '+201000000004'),
  ('b0000000-0000-4000-8000-000000000005', 'subject-step11a@example.invalid', '+201000000005');

insert into public.user_roles (user_id, role) values
  ('b0000000-0000-4000-8000-000000000001', 'pharmacy_owner'),
  ('b0000000-0000-4000-8000-000000000002', 'pharmacist'),
  ('b0000000-0000-4000-8000-000000000003', 'intern'),
  ('b0000000-0000-4000-8000-000000000005', 'pharmacist'),
  ('b0000000-0000-4000-8000-000000000005', 'pharmacy_owner');

insert into public.admin_users (user_id)
values ('b0000000-0000-4000-8000-000000000004');

insert into public.governorates (id, name_ar, name_en, is_active)
overriding system value
values (990, 'محافظة حذف اختبارية', 'Deletion Test Governorate', true)
on conflict (id) do update set is_active = true;

insert into public.universities (id, name_ar, name_en, governorate_id, is_active)
overriding system value
values (990, 'جامعة حذف اختبارية', 'Deletion Test University', 990, true)
on conflict (id) do update set is_active = true;

insert into public.syndicate_branches (id, name_ar, name_en, is_active)
overriding system value
values (990, 'فرع حذف اختباري', 'Deletion Test Branch', true)
on conflict (id) do update set is_active = true;

insert into public.practitioner_details (user_id, university_id, graduation_year)
values
  ('b0000000-0000-4000-8000-000000000002', 990, 2025),
  ('b0000000-0000-4000-8000-000000000003', 990, 2027),
  ('b0000000-0000-4000-8000-000000000005', 990, 2024);

insert into public.pharmacies (
  id, owner_id, name, license_holder_name, manager_name, license_number,
  governorate_id, address, status
) values
  ('b1000000-0000-4000-8000-000000000001',
   'b0000000-0000-4000-8000-000000000001', 'Deletion owner pharmacy',
   'Deletion License Holder', 'Deletion Manager', 'DEL-OWNER', 990,
   'Deletion test address number one', 'verified'),
  ('b1000000-0000-4000-8000-000000000002',
   'b0000000-0000-4000-8000-000000000003', 'Unrelated pharmacy',
   'Other License Holder', 'Other Manager', 'DEL-OTHER', 990,
   'Deletion test address number two', 'verified');

insert into public.notification_preferences (user_id)
values ('b0000000-0000-4000-8000-000000000001');
insert into public.device_tokens (user_id, token, platform)
values (
  'b0000000-0000-4000-8000-000000000001',
  'step11a-owner-device-token-000000001', 'android'
);
insert into public.subscriptions (
  user_id, plan_id, applications_limit, starts_at, ends_at, granted_note
) select
  'b0000000-0000-4000-8000-000000000001', p.id, 10,
  now(), now() + interval '7 days', 'Disposable Step 11a fixture'
from public.plans as p where p.code = 'basic_week';

insert into public.jobs (
  id, pharmacy_id, owner_id, title, description, target_role,
  employment_type, governorate_id, status, expires_at
) values
  ('b2000000-0000-4000-8000-000000000001',
   'b1000000-0000-4000-8000-000000000001',
   'b0000000-0000-4000-8000-000000000001', 'Deletion owner job',
   'A valid job used by the account deletion regression test',
   'pharmacist', 'full_time', 990, 'open', now() + interval '7 days'),
  ('b2000000-0000-4000-8000-000000000002',
   'b1000000-0000-4000-8000-000000000002',
   'b0000000-0000-4000-8000-000000000003', 'Unrelated deletion job',
   'An unrelated job that must survive another account deletion',
   'intern', 'part_time', 990, 'open', now() + interval '7 days');

insert into public.applications (
  id, job_id, applicant_id, pharmacy_id, owner_id, status, quota_source,
  applicant_snapshot, job_snapshot, consented_at
) values
  ('b3000000-0000-4000-8000-000000000001',
   'b2000000-0000-4000-8000-000000000001',
   'b0000000-0000-4000-8000-000000000002',
   'b1000000-0000-4000-8000-000000000001',
   'b0000000-0000-4000-8000-000000000001', 'submitted', 'free',
   '{"full_name":"Deletion Applicant","contact_phone":"+201000000002"}',
   '{"title":"Deletion owner job","pharmacy_name":"Deletion owner pharmacy"}', now()),
  ('b3000000-0000-4000-8000-000000000002',
   'b2000000-0000-4000-8000-000000000002',
   'b0000000-0000-4000-8000-000000000002',
   'b1000000-0000-4000-8000-000000000002',
   'b0000000-0000-4000-8000-000000000003', 'submitted', 'free',
   '{"full_name":"Deletion Applicant","contact_phone":"+201000000002"}',
   '{"title":"Unrelated deletion job","pharmacy_name":"Unrelated pharmacy"}', now());

insert into public.notifications (user_id, event_type, entity_id, event_key, data)
values (
  'b0000000-0000-4000-8000-000000000002',
  'application_status_changed',
  'b3000000-0000-4000-8000-000000000001',
  'step11a:application-status',
  '{"status":"shortlisted"}'
) on conflict (event_key) do nothing;

insert into public.verification_requests (
  id, user_id, kind, document_type, status, registration_number, branch_id,
  claimed_expiry_date, upload_batch_id, challenge_code,
  challenge_expires_at, consented_at, submitted_at, submitted_full_name,
  claimed_by, claimed_at, reviewed_by, reviewed_at
) values (
  'b4000000-0000-4000-8000-000000000001',
  'b0000000-0000-4000-8000-000000000005', 'pharmacist', 'syndicate_card',
  'approved', 'REG-STEP11A', 990, current_date + 365,
  'b4100000-0000-4000-8000-000000000001', 'ABC123', now() + interval '30 minutes',
  now(), now(), 'Verification Subject',
  'b0000000-0000-4000-8000-000000000004', now(),
  'b0000000-0000-4000-8000-000000000004', now()
);

insert into public.verified_credentials (
  user_id, kind, registration_number, branch_id, expires_on,
  verified_at, verified_by, request_id
) values (
  'b0000000-0000-4000-8000-000000000005', 'pharmacist', 'REG-STEP11A', 990,
  current_date + 365, now(), 'b0000000-0000-4000-8000-000000000004',
  'b4000000-0000-4000-8000-000000000001'
);

insert into public.verification_audit (request_id, actor_id, action)
values (
  'b4000000-0000-4000-8000-000000000001',
  'b0000000-0000-4000-8000-000000000004', 'approved'
);

insert into public.pharmacy_verification_requests (
  id, pharmacy_id, user_id, applicant_relation, applicant_id_type,
  applicant_full_name, status, upload_batch_id, challenge_code,
  challenge_expires_at, consented_at, submitted_at,
  claimed_by, claimed_at, reviewed_by, reviewed_at
) values (
  'b4200000-0000-4000-8000-000000000001',
  'b1000000-0000-4000-8000-000000000002',
  'b0000000-0000-4000-8000-000000000003', 'manager', 'national_id',
  'Pharmacy Verification Subject', 'approved',
  'b4300000-0000-4000-8000-000000000001', 'DEF456',
  now() + interval '30 minutes', now(), now(),
  'b0000000-0000-4000-8000-000000000004', now(),
  'b0000000-0000-4000-8000-000000000004', now()
);

insert into public.pharmacy_verification_audit (request_id, actor_id, action)
values (
  'b4200000-0000-4000-8000-000000000001',
  'b0000000-0000-4000-8000-000000000004', 'approved'
);

insert into auth.sessions (id, user_id, created_at, updated_at) values
  ('b5000000-0000-4000-8000-000000000001',
   'b0000000-0000-4000-8000-000000000002', now(), now()),
  ('b5000000-0000-4000-8000-000000000002',
   'b0000000-0000-4000-8000-000000000003',
   now() - interval '10 minutes', now()),
  ('b5000000-0000-4000-8000-000000000003',
   'b0000000-0000-4000-8000-000000000004', now(), now());

set local role service_role;
select is(
  public.reserve_account_deletion(
    'b0000000-0000-4000-8000-000000000002',
    'b5000000-0000-4000-8000-000000000001', now(), 'aal1'
  ), 'allowed', 'Fresh OTP session can reserve deletion work'
);
select is(
  public.reserve_account_deletion(
    'b0000000-0000-4000-8000-000000000002',
    'b5000000-0000-4000-8000-000000000001', now(), 'aal1'
  ), 'busy', 'Concurrent deletion invocation is blocked by the lease'
);
select is(
  public.reserve_account_deletion(
    'b0000000-0000-4000-8000-000000000002',
    'b5000000-0000-4000-8000-000000000001',
    now() - interval '10 minutes', 'aal1'
  ), 'recent_auth_required', 'A stale OTP proof cannot reserve deletion work'
);
select is(
  public.reserve_account_deletion(
    'b0000000-0000-4000-8000-000000000003',
    'b5000000-0000-4000-8000-000000000002', now(), 'aal1'
  ), 'recent_auth_required', 'An old Auth session cannot reserve deletion work'
);
select is(
  public.reserve_account_deletion(
    'b0000000-0000-4000-8000-000000000004',
    'b5000000-0000-4000-8000-000000000003', now(), 'aal1'
  ), 'recent_auth_required', 'An administrator requires AAL2'
);
select is(
  public.reserve_account_deletion(
    'b0000000-0000-4000-8000-000000000004',
    'b5000000-0000-4000-8000-000000000003', now(), 'aal2'
  ), 'allowed', 'A recently authenticated AAL2 administrator can reserve work'
);
set local role postgres;

delete from auth.users
where id = 'b0000000-0000-4000-8000-000000000004';

select is((select claimed_by from public.verification_requests
  where id = 'b4000000-0000-4000-8000-000000000001'), null::uuid,
  'Deleting an admin clears practitioner claim ownership');
select is((select claimed_at from public.verification_requests
  where id = 'b4000000-0000-4000-8000-000000000001'), null::timestamptz,
  'Deleting an admin clears the matching claim timestamp');
select is((select reviewed_by from public.verification_requests
  where id = 'b4000000-0000-4000-8000-000000000001'), null::uuid,
  'Deleting an admin clears reviewer ownership');
select is((select verified_by from public.verified_credentials
  where user_id = 'b0000000-0000-4000-8000-000000000005'),
  '00000000-0000-0000-0000-000000000000'::uuid,
  'Deleting a reviewer preserves another user credential without attribution');
select is((select count(*)::integer from public.verification_audit
  where actor_id = 'b0000000-0000-4000-8000-000000000004'), 0,
  'Deleting an admin erases audit rows attributable to that account');
select is((select claimed_by from public.pharmacy_verification_requests
  where id = 'b4200000-0000-4000-8000-000000000001'), null::uuid,
  'Deleting an admin clears pharmacy claim ownership');
select is((select claimed_at from public.pharmacy_verification_requests
  where id = 'b4200000-0000-4000-8000-000000000001'), null::timestamptz,
  'Deleting an admin clears the pharmacy claim timestamp');
select is((select reviewed_by from public.pharmacy_verification_requests
  where id = 'b4200000-0000-4000-8000-000000000001'), null::uuid,
  'Deleting an admin clears pharmacy reviewer ownership');
select is((select count(*)::integer from public.pharmacy_verification_audit
  where actor_id = 'b0000000-0000-4000-8000-000000000004'), 0,
  'Deleting an admin erases pharmacy audit rows attributable to that account');

delete from auth.users
where id = 'b0000000-0000-4000-8000-000000000001';

select is((select count(*)::integer from public.applications
  where id = 'b3000000-0000-4000-8000-000000000001'), 0,
  'Deleting an owner erases another user application to the owner job');
select is((select count(*)::integer from public.notifications
  where entity_id = 'b3000000-0000-4000-8000-000000000001'), 0,
  'Deleting an owner erases cross-user notifications for the erased application');
select is((select count(*)::integer from public.applications
  where id = 'b3000000-0000-4000-8000-000000000002'), 1,
  'An unrelated cross-user application remains intact');
select is((select count(*)::integer from public.pharmacies
  where id = 'b1000000-0000-4000-8000-000000000002'), 1,
  'Another user pharmacy remains intact');
select is((select count(*)::integer from public.device_tokens
  where user_id = 'b0000000-0000-4000-8000-000000000001'), 0,
  'Owner device tokens are erased');
select is((select count(*)::integer from public.notification_preferences
  where user_id = 'b0000000-0000-4000-8000-000000000001'), 0,
  'Owner notification preferences are erased');
select is((select count(*)::integer from public.subscriptions
  where user_id = 'b0000000-0000-4000-8000-000000000001'), 0,
  'Owner subscriptions are erased');

delete from auth.users
where id = 'b0000000-0000-4000-8000-000000000005';

select is((select count(*)::integer from public.verification_requests
  where id = 'b4000000-0000-4000-8000-000000000001'), 0,
  'Deleting a verification subject erases the request');
select is((select count(*)::integer from public.verification_audit
  where request_id = 'b4000000-0000-4000-8000-000000000001'), 0,
  'Deleting a verification subject erases request audit history');
select is((select count(*)::integer from public.user_roles
  where user_id = 'b0000000-0000-4000-8000-000000000005'), 0,
  'All roles of a multi-role account are erased');

select * from finish();
rollback;
