-- Step 9a: application plans, subscriptions, and immutable applications.

create table public.plans (
  id smallint generated always as identity primary key,
  code text not null,
  audience text not null check (audience = 'practitioner'),
  name_ar text not null,
  name_en text not null,
  applications_included integer not null check (applications_included > 0),
  duration_days integer not null check (duration_days > 0),
  price_piasters integer not null check (price_piasters >= 0),
  is_active boolean not null default true,
  constraint uq_plans_code unique (code)
);

alter table public.plans enable row level security;
revoke all on public.plans from public, anon, authenticated;
revoke all on sequence public.plans_id_seq from public, anon, authenticated;
grant select on public.plans to authenticated;

create policy plans_select_active on public.plans
  for select to authenticated
  using (is_active = true);

-- Placeholder catalog entries. Replace display prices only after pricing is
-- approved; no billing or payment behavior is attached to these rows.
insert into public.plans (
  code, audience, name_ar, name_en, applications_included,
  duration_days, price_piasters, is_active
) values
  ('basic_week', 'practitioner', 'الأسبوع الأساسي', 'Basic Week', 10, 7, 0, true),
  ('pro_month', 'practitioner', 'الشهر الاحترافي', 'Pro Month', 50, 30, 0, true);

create table public.subscriptions (
  id uuid primary key default extensions.gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  plan_id smallint not null references public.plans(id),
  status text not null default 'active'
    check (status in ('active', 'cancelled')),
  applications_limit integer not null check (applications_limit > 0),
  applications_used integer not null default 0,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  granted_note text,
  created_at timestamptz not null default now(),
  constraint subscriptions_usage_check check (
    applications_used >= 0 and applications_used <= applications_limit
  ),
  constraint subscriptions_dates_check check (ends_at > starts_at)
);

create index idx_subscriptions_user_ends_at
  on public.subscriptions (user_id, ends_at desc);
create index idx_subscriptions_active_capacity
  on public.subscriptions (user_id, ends_at, id)
  where status = 'active' and applications_used < applications_limit;

alter table public.subscriptions enable row level security;
revoke all on public.subscriptions from public, anon, authenticated;
grant select on public.subscriptions to authenticated;

create policy subscriptions_select_own on public.subscriptions
  for select to authenticated
  using (user_id = (select auth.uid()));

create table public.applications (
  id uuid primary key default extensions.gen_random_uuid(),
  job_id uuid not null references public.jobs(id) on delete cascade,
  applicant_id uuid not null references auth.users(id) on delete cascade,
  pharmacy_id uuid not null references public.pharmacies(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'submitted'
    check (status in ('submitted', 'shortlisted', 'rejected', 'hired', 'withdrawn')),
  quota_source text not null check (quota_source in ('free', 'subscription')),
  subscription_id uuid references public.subscriptions(id),
  applicant_snapshot jsonb not null
    check (jsonb_typeof(applicant_snapshot) = 'object'),
  job_snapshot jsonb not null
    check (jsonb_typeof(job_snapshot) = 'object'),
  consented_at timestamptz not null,
  status_changed_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint uq_applications_job_applicant unique (job_id, applicant_id),
  constraint applications_quota_subscription_check check (
    (quota_source = 'free' and subscription_id is null)
    or (quota_source = 'subscription' and subscription_id is not null)
  )
);

create index idx_applications_applicant_keyset
  on public.applications (applicant_id, created_at desc, id desc);
create index idx_applications_job_keyset
  on public.applications (job_id, created_at desc, id desc);
create index idx_applications_owner_id
  on public.applications (owner_id);
create index idx_applications_subscription_id
  on public.applications (subscription_id);
create index idx_applications_applicant_quota_created
  on public.applications (applicant_id, quota_source, created_at desc);

create trigger set_applications_updated_at
  before update on public.applications
  for each row execute function private.set_updated_at();

alter table public.applications enable row level security;
revoke all on public.applications from public, anon, authenticated;

comment on column public.applications.owner_id is
  'Denormalized job owner. Pharmacy ownership transfer does not exist.';
comment on column public.applications.applicant_snapshot is
  'Consent-backed immutable applicant data captured when applying.';
comment on column public.applications.job_snapshot is
  'Immutable job, pharmacy, and governorate display data captured when applying.';
