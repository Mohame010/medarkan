-- Step 6a SQL Editor checks for DEV only. Run checks separately.
-- These statements are read-only. Use real DEV UUIDs for the placeholders.
-- The SQL Editor normally runs as postgres; SET LOCAL simulates RPC roles.

-- Expected: all new tables have rowsecurity = true.
select relname, relrowsecurity from pg_class
where oid in ('public.verified_credentials'::regclass,
              'public.verification_audit'::regclass);

-- Expected: no direct audit grants to anon, authenticated, or service_role.
select grantee, privilege_type from information_schema.role_table_grants
where table_schema='public' and table_name='verification_audit';

-- Expected: only service_role has EXECUTE on both public purge wrappers.
select routine_name, grantee, privilege_type
from information_schema.routine_privileges
where routine_schema='public' and routine_name in
  ('list_purgeable_verification_files','mark_verification_files_purged');

-- Replace ADMIN_UUID with a DEV admin_users.user_id whose JWT is aal2.
-- Expected: true, true. Rollback restores the editor session.
begin;
set local role authenticated;
set local "request.jwt.claims" = '{"sub":"ADMIN_UUID","role":"authenticated","aal":"aal2"}';
select * from public.get_my_admin_status();
rollback;

-- Replace ADMIN_UUID with that same admin at aal1.
-- Expected: true, false; admin queue raises exactly forbidden.
begin;
set local role authenticated;
set local "request.jwt.claims" = '{"sub":"ADMIN_UUID","role":"authenticated","aal":"aal1"}';
select * from public.get_my_admin_status();
-- Run separately if checking the error: select * from public.admin_list_verification_queue();
rollback;

-- Replace USER_UUID with a non-admin DEV user.
-- Expected: false, true; queue raises exactly forbidden.
begin;
set local role authenticated;
set local "request.jwt.claims" = '{"sub":"USER_UUID","role":"authenticated","aal":"aal2"}';
select * from public.get_my_admin_status();
-- Run separately if checking the error: select * from public.admin_list_verification_queue();
rollback;

-- Expected: optional Step 5a own-draft policy appears only if previously applied.
-- Its presence does not permit another user's files because it checks auth.uid().
select policyname, cmd, roles, qual from pg_policies
where schemaname='storage' and tablename='objects'
  and policyname in ('verification_objects_select_own_draft',
                     'verification_objects_select_claimed_admin');

-- Expected: no object name here has a pending or fresh draft matching batch.
-- Use a disposable DEV bucket only; these names are file paths, not contents.
begin;
set local role service_role;
select * from public.list_purgeable_verification_files(100);
rollback;

-- Expected: returns at most the clamped limit (1..500) of closed requests
-- marked; repeating after all batches are clear returns 0. A reused request
-- can be marked again after a newer reviewed_at. Run after Storage API deletion.
-- Run separately and commit when ready:
-- begin;
-- set local role service_role;
-- select public.mark_verification_files_purged(100);
-- commit;

-- Expected: service_role can call with limit 1 and get 0 or 1; anon and
-- authenticated receive permission denied on the integer-signature RPC.
-- Use a disposable DEV project and rollback to avoid writing audit rows:
-- begin;
-- set local role service_role;
-- select public.mark_verification_files_purged(1);
-- rollback;

-- Expected under a DEV ordinary user JWT: reason_code on own request succeeds;
-- selecting claimed_by or reviewed_by raises permission denied.
-- begin;
-- set local role authenticated;
-- set local "request.jwt.claims" = '{"sub":"USER_UUID","role":"authenticated","aal":"aal1"}';
-- select id, reason_code from public.verification_requests;
-- select claimed_by from public.verification_requests;
-- rollback;

-- Expected: admin claim/read requires a real aal2 JWT. A simulated claim
-- verifies SQL authorization, but signed URL generation and Storage HTTP
-- behavior must be checked with a disposable DEV request and actual aal2 JWT.
-- Do not use real identity files for this check.

-- Expected: an ordinary authenticated user sees zero objects in both buckets,
-- including that user's own pending file and another user's file. Use a DEV
-- user with those two fixtures; substitute USER_UUID.
-- begin;
-- set local role authenticated;
-- set local "request.jwt.claims" = '{"sub":"USER_UUID","role":"authenticated","aal":"aal2"}';
-- select bucket_id, count(*) from storage.objects
--   where bucket_id in ('pharmacist-verification','YOUR_OTHER_PRIVATE_BUCKET')
--   group by bucket_id;
-- rollback;

-- Expected: an aal2 admin sees only objects of a currently claimed pending
-- request in pharmacist-verification; unclaimed requests and other buckets
-- return no rows. Substitute ADMIN_UUID and use disposable DEV fixtures.
-- begin;
-- set local role authenticated;
-- set local "request.jwt.claims" = '{"sub":"ADMIN_UUID","role":"authenticated","aal":"aal2"}';
-- select bucket_id, name from storage.objects
--   where bucket_id in ('pharmacist-verification','YOUR_OTHER_PRIVATE_BUCKET');
-- rollback;
