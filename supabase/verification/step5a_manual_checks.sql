-- Step 5a manual SQL checks.
-- Run these statements in the Supabase SQL Editor as an authenticated request
-- only where the comment says to do so. Storage HTTP API behavior is not tested
-- by this file; the API procedure is documented in docs/VERIFICATION.md.

-- Expected: returns the authenticated user's own request IDs, not permission denied.
-- Run with an authenticated user's JWT/session.
select id from public.verification_requests;

-- Expected: returns the authenticated user's own user_id, registration_number,
-- and branch_id only; RLS must still hide other users' rows.
select user_id, registration_number, branch_id
from public.verification_requests;

-- Expected: zero rows for another user's request ID.
select id
from public.verification_requests
where user_id <> (select auth.uid());

-- Expected: permission denied because clients have no direct write privilege.
insert into public.verification_requests (
  user_id, kind, document_type, upload_batch_id, challenge_code,
  challenge_expires_at, consented_at
)
values (
  (select auth.uid()), 'intern', 'intern_card', extensions.gen_random_uuid(),
  'ABC234', now() + interval '30 minutes', now()
);

-- Expected: permission denied because rate-limit columns are server-only.
select verification_attempt_count, verification_attempt_window_started_at
from public.profiles
where id = (select auth.uid());

-- Expected: permission denied because no client UPDATE policy exists.
update storage.objects
set name = name
where false;

-- Optional fallback only if the documented disposable-user Storage API test
-- proves that a new upload fails because Storage requires SELECT for RETURNING.
-- Expected after applying it: SELECT is allowed only for an object's own draft
-- request, matching batch, valid slot, and unexpired challenge.
-- Do not apply this unless the API test requires it.
/*
create policy verification_objects_select_own_draft
  on storage.objects
  for select to authenticated
  using (private.can_upload_verification_file(bucket_id, name));
*/
