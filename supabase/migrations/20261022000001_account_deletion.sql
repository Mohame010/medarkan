-- Step 11a: secure hard account deletion foundation.

-- Reviewer and claimer references must not block an administrator from
-- deleting their own account. The request and its decision timestamps remain
-- until the request owner deletes their account.
alter table public.verification_requests
  drop constraint verification_requests_reviewed_by_fkey,
  add constraint verification_requests_reviewed_by_fkey
    foreign key (reviewed_by) references auth.users(id) on delete set null,
  drop constraint verification_requests_claimed_by_fkey,
  add constraint verification_requests_claimed_by_fkey
    foreign key (claimed_by) references auth.users(id) on delete set null;

alter table public.pharmacy_verification_requests
  drop constraint pharmacy_verification_requests_claimed_by_fkey,
  add constraint pharmacy_verification_requests_claimed_by_fkey
    foreign key (claimed_by) references auth.users(id) on delete set null,
  drop constraint pharmacy_verification_requests_reviewed_by_fkey,
  add constraint pharmacy_verification_requests_reviewed_by_fkey
    foreign key (reviewed_by) references auth.users(id) on delete set null;

-- ON DELETE SET NULL fires row triggers. Clear the matching lease timestamp so
-- the existing pair constraints continue to describe an active claim.
create function private.clear_verification_claim_timestamp()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.claimed_by is null then
    new.claimed_at := null;
  end if;
  return new;
end;
$$;

revoke all on function private.clear_verification_claim_timestamp()
  from public, anon, authenticated, service_role;

create trigger clear_verification_claim_timestamp
  before update of claimed_by on public.verification_requests
  for each row execute function private.clear_verification_claim_timestamp();

create trigger clear_pharmacy_verification_claim_timestamp
  before update of claimed_by on public.pharmacy_verification_requests
  for each row execute function private.clear_verification_claim_timestamp();

-- This is short-lived orchestration state, not a deletion job or retained
-- receipt. It provides a cross-instance lease and a durable attempt limit and
-- is removed by the auth.users cascade on successful deletion.
create table private.account_deletion_attempts (
  user_id uuid primary key references auth.users(id) on delete cascade,
  window_started_at timestamptz not null default now(),
  attempt_count smallint not null default 0
    check (attempt_count between 0 and 5),
  lease_expires_at timestamptz,
  updated_at timestamptz not null default now()
);

alter table private.account_deletion_attempts enable row level security;
revoke all on private.account_deletion_attempts
  from public, anon, authenticated, service_role;

-- The Edge Function calls this only after Auth has validated the supplied JWT.
-- The database independently proves that the session is live and recent.
create function private.reserve_account_deletion(
  p_user_id uuid,
  p_session_id uuid,
  p_otp_authenticated_at timestamptz,
  p_aal text
) returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_now timestamptz := now();
  v_attempt private.account_deletion_attempts%rowtype;
begin
  if p_user_id is null or p_session_id is null
     or p_otp_authenticated_at is null then
    return 'recent_auth_required';
  end if;

  if p_otp_authenticated_at < v_now - interval '5 minutes'
     or p_otp_authenticated_at > v_now + interval '1 minute' then
    return 'recent_auth_required';
  end if;

  if not exists (
    select 1
    from auth.sessions as s
    where s.id = p_session_id
      and s.user_id = p_user_id
      and s.created_at >= v_now - interval '5 minutes'
      and s.created_at <= v_now + interval '1 minute'
  ) then
    return 'recent_auth_required';
  end if;

  if exists (
    select 1 from public.admin_users as a where a.user_id = p_user_id
  ) and p_aal is distinct from 'aal2' then
    return 'recent_auth_required';
  end if;

  insert into private.account_deletion_attempts as a (
    user_id, window_started_at, attempt_count, lease_expires_at, updated_at
  ) values (p_user_id, v_now, 0, null, v_now)
  on conflict (user_id) do nothing;

  select a.* into v_attempt
  from private.account_deletion_attempts as a
  where a.user_id = p_user_id
  for update;

  if v_attempt.lease_expires_at is not null
     and v_attempt.lease_expires_at > v_now then
    return 'busy';
  end if;

  if v_attempt.window_started_at <= v_now - interval '15 minutes' then
    v_attempt.window_started_at := v_now;
    v_attempt.attempt_count := 0;
  end if;

  if v_attempt.attempt_count >= 5 then
    return 'rate_limited';
  end if;

  update private.account_deletion_attempts as a
  set window_started_at = v_attempt.window_started_at,
      attempt_count = v_attempt.attempt_count + 1,
      lease_expires_at = v_now + interval '30 seconds',
      updated_at = v_now
  where a.user_id = p_user_id;

  return 'allowed';
end;
$$;

revoke all on function private.reserve_account_deletion(
  uuid, uuid, timestamptz, text
) from public, anon, authenticated;
grant execute on function private.reserve_account_deletion(
  uuid, uuid, timestamptz, text
) to service_role;

create function public.reserve_account_deletion(
  p_user_id uuid,
  p_session_id uuid,
  p_otp_authenticated_at timestamptz,
  p_aal text
) returns text
language sql
security invoker
set search_path = ''
as $$
  select private.reserve_account_deletion(
    p_user_id, p_session_id, p_otp_authenticated_at, p_aal
  );
$$;

revoke all on function public.reserve_account_deletion(
  uuid, uuid, timestamptz, text
) from public, anon, authenticated;
grant execute on function public.reserve_account_deletion(
  uuid, uuid, timestamptz, text
) to service_role;

-- Storage rows are read only to obtain names. Objects are removed exclusively
-- through the Storage API by the Edge Function.
create function private.list_account_storage_objects(
  p_user_id uuid,
  p_after_name text default null,
  p_limit integer default 100
) returns setof text
language sql
stable
security definer
set search_path = ''
as $$
  select o.name
  from storage.objects as o
  where o.bucket_id = 'pharmacist-verification'
    and o.name like p_user_id::text || '/%'
    and (p_after_name is null or o.name > p_after_name)
  order by o.name
  limit least(100, greatest(1, coalesce(p_limit, 100)));
$$;

revoke all on function private.list_account_storage_objects(uuid, text, integer)
  from public, anon, authenticated;
grant execute on function private.list_account_storage_objects(uuid, text, integer)
  to service_role;

create function public.list_account_storage_objects(
  p_user_id uuid,
  p_after_name text default null,
  p_limit integer default 100
) returns setof text
language sql
security invoker
set search_path = ''
as $$
  select * from private.list_account_storage_objects(
    p_user_id, p_after_name, p_limit
  );
$$;

revoke all on function public.list_account_storage_objects(uuid, text, integer)
  from public, anon, authenticated;
grant execute on function public.list_account_storage_objects(uuid, text, integer)
  to service_role;

-- Full-erasure policy. This trigger runs inside the Auth hard-delete
-- transaction before ordinary cascades:
-- 1. Remove other users' inbox events that point at erased applications.
-- 2. Remove subject and actor verification audit history.
-- 3. Anonymize reviewer attribution on credentials that must remain valid for
--    other users.
create function private.prepare_account_hard_delete()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from public.notifications as n
  where n.event_type in ('new_application', 'application_status_changed')
    and n.entity_id in (
    select a.id
    from public.applications as a
    where a.applicant_id = old.id
       or a.owner_id = old.id
       or exists (
         select 1 from public.jobs as j
         where j.id = a.job_id and j.owner_id = old.id
       )
       or exists (
         select 1 from public.pharmacies as p
         where p.id = a.pharmacy_id and p.owner_id = old.id
       )
  );

  delete from public.verification_audit as a
  where a.actor_id = old.id
     or a.request_id in (
       select r.id from public.verification_requests as r
       where r.user_id = old.id
     );

  delete from public.pharmacy_verification_audit as a
  where a.actor_id = old.id
     or a.request_id in (
       select r.id from public.pharmacy_verification_requests as r
       where r.user_id = old.id
          or exists (
            select 1 from public.pharmacies as p
            where p.id = r.pharmacy_id and p.owner_id = old.id
          )
     );

  update public.verified_credentials as c
  set verified_by = '00000000-0000-0000-0000-000000000000'::uuid
  where c.verified_by = old.id
    and c.user_id <> old.id;

  return old;
end;
$$;

revoke all on function private.prepare_account_hard_delete()
  from public, anon, authenticated, service_role;

create trigger prepare_account_hard_delete
  before delete on auth.users
  for each row execute function private.prepare_account_hard_delete();
