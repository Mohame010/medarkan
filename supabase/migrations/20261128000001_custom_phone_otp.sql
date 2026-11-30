create table if not exists public.otp_verifications (
  id uuid primary key default gen_random_uuid(),
  phone text not null unique,
  code_hash text not null,
  expires_at timestamptz not null,
  attempts integer not null default 0,
  max_attempts integer not null default 5,
  blocked_until timestamptz,
  created_at timestamptz not null default now()
);

alter table public.otp_verifications enable row level security;
revoke all on table public.otp_verifications from anon, authenticated;

create index if not exists otp_verifications_expires_at_idx
  on public.otp_verifications (expires_at);
