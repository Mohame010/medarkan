-- Step 8a: owner-managed pharmacy jobs. Seekers use RPCs, not direct table reads.

create table public.jobs (
  id uuid primary key default extensions.gen_random_uuid(),
  pharmacy_id uuid not null references public.pharmacies(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  description text not null,
  target_role text not null check (
    target_role in ('pharmacist', 'intern', 'both')
  ),
  employment_type text not null check (
    employment_type in ('full_time', 'part_time', 'shift')
  ),
  governorate_id smallint not null references public.governorates(id),
  area text,
  salary_min_piasters integer,
  salary_max_piasters integer,
  salary_period text,
  housing_provided boolean not null default false,
  transport_allowance boolean not null default false,
  status text not null default 'open' check (status in ('open', 'closed')),
  expires_at timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint jobs_title_length_check
    check (char_length(title) between 5 and 100),
  constraint jobs_description_length_check
    check (char_length(description) between 20 and 2000),
  constraint jobs_area_length_check
    check (area is null or char_length(area) between 2 and 80),
  constraint jobs_title_control_check
    check (title !~ E'[\u0000-\u001F\u007F-\u009F]'),
  constraint jobs_description_control_check
    check (description !~ E'[\u0000-\u001F\u007F-\u009F]'),
  constraint jobs_area_control_check
    check (area is null or area !~ E'[\u0000-\u001F\u007F-\u009F]'),
  constraint jobs_salary_min_check check (
    salary_min_piasters is null
    or salary_min_piasters between 1 and 100000000
  ),
  constraint jobs_salary_max_check check (
    salary_max_piasters is null
    or salary_max_piasters between 1 and 100000000
  ),
  constraint jobs_salary_order_check check (
    salary_min_piasters is null
    or salary_max_piasters is null
    or salary_min_piasters <= salary_max_piasters
  ),
  constraint jobs_salary_period_value_check check (
    salary_period is null or salary_period in ('month', 'shift')
  ),
  constraint jobs_salary_period_presence_check check (
    ((salary_min_piasters is null and salary_max_piasters is null)
      and salary_period is null)
    or
    ((salary_min_piasters is not null or salary_max_piasters is not null)
      and salary_period is not null)
  )
);

create index idx_jobs_open_keyset
  on public.jobs (created_at desc, id desc)
  where status = 'open';
create index idx_jobs_governorate_id on public.jobs (governorate_id);
create index idx_jobs_pharmacy_id on public.jobs (pharmacy_id);
create index idx_jobs_owner_created_at on public.jobs (owner_id, created_at);
create index idx_jobs_open_pharmacy
  on public.jobs (pharmacy_id)
  where status = 'open';

create trigger set_jobs_updated_at
  before update on public.jobs
  for each row execute function private.set_updated_at();

alter table public.jobs enable row level security;
revoke all on public.jobs from public, anon, authenticated;
grant select (
  id, pharmacy_id, owner_id, title, description, target_role,
  employment_type, governorate_id, area, salary_min_piasters,
  salary_max_piasters, salary_period, housing_provided,
  transport_allowance, status, expires_at, created_at, updated_at
) on public.jobs to authenticated;

create policy jobs_select_own on public.jobs
  for select to authenticated
  using (owner_id = (select auth.uid()));
