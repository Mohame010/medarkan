-- Lookup Tables: governorates, universities, syndicate_branches
-- Purpose: Reference data for Egypt regions, universities, and syndicate branches.
-- Access: Read-only for anon and authenticated users when active. Write blocked for clients.

-- Table: public.governorates
create table public.governorates (
  id smallint generated always as identity primary key,
  name_ar text not null,
  name_en text not null,
  is_active boolean not null default true,
  constraint uq_governorates_name_ar unique (name_ar),
  constraint uq_governorates_name_en unique (name_en)
);

create index idx_governorates_is_active on public.governorates (is_active);

alter table public.governorates enable row level security;

revoke all on public.governorates from public;
revoke all on public.governorates from anon;
revoke all on public.governorates from authenticated;

grant select on public.governorates to anon, authenticated;

create policy governorates_select_active on public.governorates
  for select
  to anon, authenticated
  using (is_active = true);

-- Table: public.universities
create table public.universities (
  id smallint generated always as identity primary key,
  name_ar text not null,
  name_en text not null,
  governorate_id smallint not null references public.governorates(id),
  is_active boolean not null default true,
  constraint uq_universities_name_ar_gov unique (name_ar, governorate_id),
  constraint uq_universities_name_en_gov unique (name_en, governorate_id)
);

create index idx_universities_governorate_id on public.universities (governorate_id);
create index idx_universities_is_active on public.universities (is_active);

alter table public.universities enable row level security;

revoke all on public.universities from public;
revoke all on public.universities from anon;
revoke all on public.universities from authenticated;

grant select on public.universities to anon, authenticated;

create policy universities_select_active on public.universities
  for select
  to anon, authenticated
  using (is_active = true);

-- Table: public.syndicate_branches (flat list)
create table public.syndicate_branches (
  id smallint generated always as identity primary key,
  name_ar text not null,
  name_en text not null,
  is_active boolean not null default true,
  constraint uq_syndicate_branches_name_ar unique (name_ar),
  constraint uq_syndicate_branches_name_en unique (name_en)
);

create index idx_syndicate_branches_is_active on public.syndicate_branches (is_active);

alter table public.syndicate_branches enable row level security;

revoke all on public.syndicate_branches from public;
revoke all on public.syndicate_branches from anon;
revoke all on public.syndicate_branches from authenticated;

grant select on public.syndicate_branches to anon, authenticated;

create policy syndicate_branches_select_active on public.syndicate_branches
  for select
  to anon, authenticated
  using (is_active = true);
