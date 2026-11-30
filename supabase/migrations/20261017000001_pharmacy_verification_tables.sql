-- Step 7a: pharmacy verification tables and duplicate-pharmacy guard.
-- Preflight: run the duplicate query in step7a_manual_checks.sql before applying.

create unique index uq_pharmacies_owner_license_governorate
  on public.pharmacies (owner_id, license_number, governorate_id);

create table public.pharmacy_verification_requests (
  id uuid primary key default extensions.gen_random_uuid(),
  pharmacy_id uuid not null references public.pharmacies(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  applicant_relation text not null check (
    applicant_relation in ('license_holder', 'manager', 'lessee_partner')
  ),
  applicant_id_type text not null check (
    applicant_id_type in ('syndicate_card', 'national_id')
  ),
  applicant_full_name text not null check (
    char_length(applicant_full_name) between 5 and 150
  ),
  status text not null default 'draft' check (
    status in ('draft', 'pending', 'needs_resubmission', 'approved', 'rejected')
  ),
  upload_batch_id uuid not null,
  challenge_code text not null check (char_length(challenge_code) = 6),
  challenge_expires_at timestamptz not null,
  consented_at timestamptz not null,
  submitted_at timestamptz,
  submitted_data jsonb,
  claimed_by uuid references auth.users(id),
  claimed_at timestamptz,
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  reason_code text check (reason_code is null or reason_code in (
    'applicant_mismatch', 'license_mismatch', 'facade_mismatch', 'code_invalid',
    'document_unreadable', 'document_suspicious', 'authorization_missing', 'other'
  )),
  files_deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint pharmacy_verification_requests_claim_pair_check
    check ((claimed_by is null) = (claimed_at is null))
);

create unique index uq_pharmacy_verification_requests_one_open
  on public.pharmacy_verification_requests (pharmacy_id)
  where status in ('draft', 'pending', 'needs_resubmission');
create index idx_pharmacy_verification_requests_pharmacy_id
  on public.pharmacy_verification_requests (pharmacy_id);
create index idx_pharmacy_verification_requests_user_id
  on public.pharmacy_verification_requests (user_id);
create index idx_pharmacy_verification_requests_user_status
  on public.pharmacy_verification_requests (user_id, status);
create index idx_pharmacy_verification_requests_user_batch
  on public.pharmacy_verification_requests (user_id, upload_batch_id, status);
create index idx_pharmacy_verification_requests_pending_queue
  on public.pharmacy_verification_requests (submitted_at, id)
  where status = 'pending';
create index idx_pharmacy_verification_requests_claimed_by
  on public.pharmacy_verification_requests (claimed_by)
  where claimed_by is not null;

create trigger set_pharmacy_verification_requests_updated_at
  before update on public.pharmacy_verification_requests
  for each row execute function private.set_updated_at();

alter table public.pharmacy_verification_requests enable row level security;
revoke all on public.pharmacy_verification_requests from public, anon, authenticated;
grant select (
  id, pharmacy_id, user_id, applicant_relation, applicant_id_type,
  applicant_full_name, status, upload_batch_id, challenge_code,
  challenge_expires_at, submitted_at, reason_code, created_at, updated_at
) on public.pharmacy_verification_requests to authenticated;
create policy pharmacy_verification_requests_select_own
  on public.pharmacy_verification_requests for select to authenticated
  using ((select auth.uid()) = user_id);

create table public.pharmacy_verification_audit (
  id bigint generated always as identity primary key,
  request_id uuid not null,
  actor_id uuid not null,
  action text not null check (
    action in ('claimed', 'released', 'approved', 'rejected',
               'needs_resubmission', 'files_purged')
  ),
  reason_code text check (reason_code is null or reason_code in (
    'applicant_mismatch', 'license_mismatch', 'facade_mismatch', 'code_invalid',
    'document_unreadable', 'document_suspicious', 'authorization_missing', 'other'
  )),
  created_at timestamptz not null default now()
);
create index idx_pharmacy_verification_audit_request_created
  on public.pharmacy_verification_audit (request_id, created_at);
create index idx_pharmacy_verification_audit_actor_created
  on public.pharmacy_verification_audit (actor_id, created_at);

create function private.prevent_pharmacy_verification_audit_change()
returns trigger language plpgsql set search_path = '' as $$
begin
  if current_user <> (
    select pg_catalog.pg_get_userbyid(c.relowner)
    from pg_catalog.pg_class c
    where c.oid = 'public.pharmacy_verification_audit'::pg_catalog.regclass
  ) then
    raise exception 'audit_immutable';
  end if;
  return case when tg_op = 'DELETE' then old else new end;
end;
$$;
revoke all on function private.prevent_pharmacy_verification_audit_change()
  from public, anon, authenticated, service_role;
create trigger pharmacy_verification_audit_immutable
  before update or delete on public.pharmacy_verification_audit
  for each row execute function private.prevent_pharmacy_verification_audit_change();

alter table public.pharmacy_verification_audit enable row level security;
revoke all on public.pharmacy_verification_audit
  from public, anon, authenticated, service_role;
revoke all on sequence public.pharmacy_verification_audit_id_seq
  from public, anon, authenticated, service_role;
