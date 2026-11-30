-- Migration: 20261012000003_pharmacies.sql
-- Table: public.pharmacies
-- Purpose: Registered pharmacies claimed by pharmacy owners.
-- Access: Authenticated users can view only their own pharmacies. Direct client writes are revoked.

create table public.pharmacies (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  license_holder_name text not null,
  manager_name text not null,
  license_number text not null,
  governorate_id smallint not null references public.governorates(id),
  address text not null,
  status text not null default 'unverified' check (status in ('unverified', 'pending', 'verified', 'rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index idx_pharmacies_owner_id on public.pharmacies (owner_id);
create index idx_pharmacies_governorate_id on public.pharmacies (governorate_id);

-- Partial unique index: only verified claims enforce unique license per governorate.
-- Unverified/pending claims must not block the genuine owner from claiming/verifying.
create unique index idx_pharmacies_verified_license_unique
  on public.pharmacies (license_number, governorate_id)
  where status = 'verified';

-- Trigger: auto-update updated_at timestamp on change
create trigger set_pharmacies_updated_at
  before update on public.pharmacies
  for each row execute function private.set_updated_at();

alter table public.pharmacies enable row level security;

revoke all on public.pharmacies from public;
revoke all on public.pharmacies from anon;
revoke all on public.pharmacies from authenticated;

grant select on public.pharmacies to authenticated;

create policy pharmacies_select_own on public.pharmacies
  for select
  to authenticated
  using ((select auth.uid()) = owner_id);
