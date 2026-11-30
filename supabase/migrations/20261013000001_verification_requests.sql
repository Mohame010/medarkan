-- Step 5a: practitioner verification request history and client access controls.

alter table public.profiles
  add column verification_attempt_window_started_at timestamptz,
  add column verification_attempt_count integer not null default 0,
  add constraint profiles_verification_attempt_count_nonnegative
    check (verification_attempt_count >= 0);

revoke select (verification_attempt_window_started_at, verification_attempt_count)
  on public.profiles from anon, authenticated;
revoke update (verification_attempt_window_started_at, verification_attempt_count)
  on public.profiles from anon, authenticated;

create table public.verification_requests (
  id uuid primary key default extensions.gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null check (kind in ('pharmacist', 'intern')),
  document_type text not null check (
    document_type in ('syndicate_card', 'intern_card', 'enrollment_certificate')
  ),
  status text not null default 'draft' check (
    status in ('draft', 'pending', 'needs_resubmission', 'approved', 'rejected')
  ),
  registration_number text,
  branch_id smallint references public.syndicate_branches(id),
  claimed_expiry_date date,
  upload_batch_id uuid not null,
  challenge_code text not null,
  challenge_expires_at timestamptz not null,
  consented_at timestamptz not null,
  submitted_at timestamptz,
  submitted_full_name text,
  files_deleted_at timestamptz,
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  reason_code text,
  reviewer_message text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint verification_requests_challenge_code_length
    check (length(challenge_code) = 6)
);

create index idx_verification_requests_user_id
  on public.verification_requests (user_id);
create index idx_verification_requests_user_status
  on public.verification_requests (user_id, status);
create index idx_verification_requests_user_batch_status
  on public.verification_requests (user_id, upload_batch_id, status);
create unique index uq_verification_requests_one_open_per_user
  on public.verification_requests (user_id)
  where status in ('draft', 'pending', 'needs_resubmission');

create trigger set_verification_requests_updated_at
  before update on public.verification_requests
  for each row execute function private.set_updated_at();

alter table public.verification_requests enable row level security;

revoke all on public.verification_requests from public;
revoke all on public.verification_requests from anon;
revoke all on public.verification_requests from authenticated;

grant select (
  id,
  user_id,
  kind,
  document_type,
  status,
  registration_number,
  branch_id,
  claimed_expiry_date,
  upload_batch_id,
  challenge_code,
  challenge_expires_at,
  submitted_at,
  created_at,
  updated_at
) on public.verification_requests to authenticated;

create policy verification_requests_select_own
  on public.verification_requests
  for select to authenticated
  using ((select auth.uid()) = user_id);
