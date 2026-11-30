-- Migration: 20261012000002_practitioner_details.sql
-- Table: public.practitioner_details
-- Purpose: Role-specific details for intern and pharmacist users.
-- Access: Authenticated users can select only their own row. Direct client writes are revoked.

create table public.practitioner_details (
  user_id uuid primary key references auth.users(id) on delete cascade,
  university_id smallint not null references public.universities(id),
  graduation_year smallint not null check (graduation_year between 1960 and 2100),
  created_at timestamptz not null default now()
);

create index idx_practitioner_details_university_id on public.practitioner_details (university_id);

alter table public.practitioner_details enable row level security;

revoke all on public.practitioner_details from public;
revoke all on public.practitioner_details from anon;
revoke all on public.practitioner_details from authenticated;

grant select on public.practitioner_details to authenticated;

create policy practitioner_details_select_own on public.practitioner_details
  for select
  to authenticated
  using ((select auth.uid()) = user_id);
