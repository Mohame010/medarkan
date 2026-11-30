-- Step 6a: admin review data. Existing migrations remain unchanged.
alter table public.verification_requests
  add column claimed_by uuid references auth.users(id),
  add column claimed_at timestamptz,
  add constraint verification_requests_reason_code_check check (
    reason_code is null or reason_code in (
      'name_mismatch', 'number_mismatch', 'photo_mismatch', 'code_invalid',
      'document_unreadable', 'document_suspicious', 'document_expired', 'other'
    )
  ),
  add constraint verification_requests_claim_pair_check check (
    (claimed_by is null) = (claimed_at is null)
  );

grant select (reason_code) on public.verification_requests to authenticated;
create index idx_verification_requests_pending_queue
  on public.verification_requests (submitted_at, id) where status = 'pending';
create index idx_verification_requests_claimed_by
  on public.verification_requests (claimed_by) where claimed_by is not null;
create index idx_verification_requests_duplicate_claim
  on public.verification_requests (branch_id, registration_number, user_id)
  where status in ('pending', 'approved') and registration_number is not null;

create table public.verified_credentials (
  user_id uuid primary key references auth.users(id) on delete cascade,
  kind text not null check (kind in ('pharmacist', 'intern')),
  registration_number text,
  branch_id smallint references public.syndicate_branches(id),
  expires_on date not null,
  verified_at timestamptz not null,
  verified_by uuid not null,
  request_id uuid not null references public.verification_requests(id) on delete cascade,
  constraint verified_credentials_kind_fields_check check (
    (kind = 'pharmacist' and registration_number is not null and branch_id is not null)
    or (kind = 'intern' and registration_number is null and branch_id is null)
  )
);
create unique index uq_verified_credentials_branch_number
  on public.verified_credentials (branch_id, registration_number)
  where registration_number is not null;
create index idx_verified_credentials_branch_id on public.verified_credentials (branch_id);
create index idx_verified_credentials_request_id on public.verified_credentials (request_id);
alter table public.verified_credentials enable row level security;
revoke all on public.verified_credentials from public, anon, authenticated;
grant select on public.verified_credentials to authenticated;
create policy verified_credentials_select_own on public.verified_credentials
  for select to authenticated using ((select auth.uid()) = user_id);

-- UUIDs are retained after account deletion for legal review. No cascade FKs.
create table public.verification_audit (
  id bigint generated always as identity primary key,
  request_id uuid not null,
  actor_id uuid not null,
  action text not null check (action in (
    'claimed', 'released', 'approved', 'rejected', 'needs_resubmission', 'files_purged'
  )),
  reason_code text check (reason_code is null or reason_code in (
    'name_mismatch', 'number_mismatch', 'photo_mismatch', 'code_invalid',
    'document_unreadable', 'document_suspicious', 'document_expired', 'other'
  )),
  created_at timestamptz not null default now()
);
create index idx_verification_audit_request_created
  on public.verification_audit (request_id, created_at);
create index idx_verification_audit_actor_created
  on public.verification_audit (actor_id, created_at);
alter table public.verification_audit enable row level security;
revoke all on public.verification_audit from public, anon, authenticated, service_role;
revoke update, delete, truncate on public.verification_audit from public, anon, authenticated, service_role;
revoke all on sequence public.verification_audit_id_seq
  from public, anon, authenticated, service_role;

create function private.prevent_verification_audit_change()
returns trigger language plpgsql set search_path = '' as $$
begin
  if current_user <> (
    select pg_catalog.pg_get_userbyid(c.relowner)
    from pg_catalog.pg_class c
    where c.oid = 'public.verification_audit'::pg_catalog.regclass
  ) then
    raise exception 'audit_immutable';
  end if;
  return case when tg_op = 'DELETE' then old else new end;
end;
$$;
revoke all on function private.prevent_verification_audit_change() from public, anon, authenticated, service_role;
create trigger prevent_verification_audit_change
  before update or delete on public.verification_audit
  for each row execute function private.prevent_verification_audit_change();
