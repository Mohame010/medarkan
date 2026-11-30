-- Step 14a: legal-consultant role, registration profile, lookups, and plans.
-- Verification, directory access, requests, and proposals are intentionally deferred.

alter table public.user_roles
  drop constraint user_roles_role_check;
alter table public.user_roles
  add constraint user_roles_role_check
  check (role in ('intern', 'pharmacist', 'pharmacy_owner', 'legal_consultant'));

-- Keep the legacy, non-client-callable role helpers schema-compatible. Supported
-- role assignment remains exclusively in the registration RPCs.
create or replace function private.add_my_role(p_role text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if p_role not in ('intern', 'pharmacist', 'pharmacy_owner', 'legal_consultant') then
    raise exception 'invalid role: %', p_role;
  end if;
  insert into public.user_roles (user_id, role)
  values (v_uid, p_role) on conflict do nothing;
end;
$$;
create or replace function private.remove_my_role(p_role text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if p_role not in ('intern', 'pharmacist', 'pharmacy_owner', 'legal_consultant') then
    raise exception 'invalid role: %', p_role;
  end if;
  delete from public.user_roles where user_id = v_uid and role = p_role;
end;
$$;
revoke execute on function private.add_my_role(text) from public, anon, authenticated;
revoke execute on function private.remove_my_role(text) from public, anon, authenticated;

create table public.bar_branches (
  id smallint generated always as identity primary key,
  name_ar text not null,
  name_en text not null,
  is_active boolean not null default true,
  constraint uq_bar_branches_name_ar unique (name_ar),
  constraint uq_bar_branches_name_en unique (name_en)
);
create index idx_bar_branches_is_active on public.bar_branches (is_active);
alter table public.bar_branches enable row level security;
revoke all on public.bar_branches from public, anon, authenticated;
revoke all on sequence public.bar_branches_id_seq from public, anon, authenticated;
grant select on public.bar_branches to anon, authenticated;
create policy bar_branches_select_active on public.bar_branches
  for select to anon, authenticated using (is_active = true);

create table public.legal_specialties (
  code text primary key,
  name_ar text not null,
  name_en text not null,
  sort_order smallint not null,
  is_active boolean not null default true,
  constraint uq_legal_specialties_name_ar unique (name_ar),
  constraint uq_legal_specialties_name_en unique (name_en),
  constraint uq_legal_specialties_sort_order unique (sort_order),
  constraint legal_specialties_sort_order_check check (sort_order > 0)
);
create index idx_legal_specialties_active_sort
  on public.legal_specialties (is_active, sort_order);
alter table public.legal_specialties enable row level security;
revoke all on public.legal_specialties from public, anon, authenticated;
grant select on public.legal_specialties to anon, authenticated;
create policy legal_specialties_select_active on public.legal_specialties
  for select to anon, authenticated using (is_active = true);

insert into public.legal_specialties (
  code, name_ar, name_en, sort_order, is_active
) values
  ('pharmacy_licensing_regulation', 'تراخيص الصيدليات والتنظيم الدوائي', 'Pharmacy licensing and regulation', 1, true),
  ('inspections_administrative_reports', 'التفتيش والمحاضر الإدارية', 'Inspections and administrative reports', 2, true),
  ('lease_property', 'الإيجارات والعقارات', 'Lease and property', 3, true),
  ('employment_labor', 'العمل والعمال', 'Employment and labor', 4, true),
  ('companies_partnerships', 'الشركات والشراكات', 'Companies and partnerships', 5, true),
  ('tax_insurance', 'الضرائب والتأمينات', 'Tax and insurance', 6, true),
  ('commercial_disputes_compensation', 'المنازعات التجارية والتعويضات', 'Commercial disputes and compensation', 7, true),
  ('drug_law_criminal', 'قانون الدواء والقضايا الجنائية', 'Drug law and criminal matters', 8, true),
  ('general_civil', 'القانون المدني العام', 'General civil law', 9, true),
  ('other', 'أخرى', 'Other', 10, true);

create table public.consultant_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  bar_registration_number text not null,
  bar_branch_id smallint not null references public.bar_branches(id),
  bar_grade text not null check (bar_grade in (
    'under_training', 'primary_courts', 'appeal_courts', 'cassation_courts'
  )),
  bar_first_registration_year smallint not null check (
    bar_first_registration_year >= 1960
  ),
  bio text not null default '' check (char_length(bio) between 0 and 300),
  hourly_rate_piasters integer not null check (
    hourly_rate_piasters between 10000 and 1000000
  ),
  rating_avg numeric(3,2) not null default 0 check (
    rating_avg between 0 and 5
  ),
  rating_count integer not null default 0 check (rating_count >= 0),
  first_verified_at timestamptz,
  is_listed boolean not null default false,
  is_suspended boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint consultant_profiles_bio_controls_check check (
    bio !~ E'[\u0000-\u001F\u007F-\u009F]'
  )
);
create index idx_consultant_profiles_bar_branch_id
  on public.consultant_profiles (bar_branch_id);
create function private.check_consultant_registration_year()
returns trigger
language plpgsql
set search_path = ''
as $$
declare v_current_year smallint :=
  extract(year from (now() at time zone 'Africa/Cairo'))::smallint;
begin
  if new.bar_first_registration_year not between 1960 and v_current_year then
    raise exception 'invalid_year';
  end if;
  return new;
end;
$$;
revoke all on function private.check_consultant_registration_year()
  from public, anon, authenticated;
create trigger check_consultant_registration_year
  before insert or update of bar_first_registration_year
  on public.consultant_profiles
  for each row execute function private.check_consultant_registration_year();
create trigger set_consultant_profiles_updated_at
  before update on public.consultant_profiles
  for each row execute function private.set_updated_at();
alter table public.consultant_profiles enable row level security;
revoke all on public.consultant_profiles from public, anon, authenticated;
grant select (
  user_id, bar_registration_number, bar_branch_id, bar_grade,
  bar_first_registration_year, bio, hourly_rate_piasters, rating_avg,
  rating_count, first_verified_at, is_listed, is_suspended, created_at, updated_at
) on public.consultant_profiles to authenticated;
create policy consultant_profiles_select_own on public.consultant_profiles
  for select to authenticated using (user_id = (select auth.uid()));

create table public.consultant_specialties (
  user_id uuid not null references public.consultant_profiles(user_id)
    on delete cascade,
  specialty_code text not null references public.legal_specialties(code),
  created_at timestamptz not null default now(),
  constraint pk_consultant_specialties primary key (user_id, specialty_code)
);
create index idx_consultant_specialties_specialty_code
  on public.consultant_specialties (specialty_code);
alter table public.consultant_specialties enable row level security;
revoke all on public.consultant_specialties from public, anon, authenticated;
grant select (user_id, specialty_code, created_at)
  on public.consultant_specialties to authenticated;
create policy consultant_specialties_select_own on public.consultant_specialties
  for select to authenticated using (user_id = (select auth.uid()));

create function private.validate_consultant_specialties(p_specialties text[])
returns text[]
language plpgsql
stable
set search_path = ''
as $$
declare
  v_specialties text[];
begin
  if p_specialties is null
     or cardinality(p_specialties) not between 1 and 5
     or array_position(p_specialties, null) is not null then
    raise exception 'invalid_specialties';
  end if;

  select pg_catalog.array_agg(s.code order by s.code)
  into v_specialties
  from (
    select private.clean_text(value) as code
    from pg_catalog.unnest(p_specialties) as u(value)
  ) as cleaned
  join public.legal_specialties as s
    on s.code = cleaned.code and s.is_active = true;

  if v_specialties is null
     or cardinality(v_specialties) <> cardinality(p_specialties)
     or cardinality(v_specialties) <> (
       select count(distinct private.clean_text(value))
       from pg_catalog.unnest(p_specialties) as u(value)
     ) then
    raise exception 'invalid_specialties';
  end if;

  return v_specialties;
end;
$$;
revoke all on function private.validate_consultant_specialties(text[])
  from public, anon, authenticated;

create function private.validate_consultant_bio(p_bio text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_bio text;
begin
  if p_bio is not null
     and p_bio ~ E'[\u0000-\u001F\u007F-\u009F]' then
    raise exception 'invalid_bio';
  end if;
  v_bio := private.clean_text(coalesce(p_bio, ''));
  if char_length(v_bio) > 300 then
    raise exception 'invalid_bio';
  end if;
  if private.job_contains_contact_info(v_bio) then
    raise exception 'contact_info_not_allowed';
  end if;
  return v_bio;
end;
$$;
revoke all on function private.validate_consultant_bio(text)
  from public, anon, authenticated;

create function private.consultant_proposal_constants()
returns table (free_limit integer, free_window interval, free_window_days integer)
language sql
immutable
security definer
set search_path = ''
as $$ select 3, interval '7 days', 7; $$;
revoke all on function private.consultant_proposal_constants()
  from public, anon, authenticated, service_role;

create function private.register_legal_consultant(
  p_full_name text,
  p_governorate_id smallint,
  p_bar_registration_number text,
  p_bar_branch_id smallint,
  p_bar_grade text,
  p_bar_first_registration_year smallint,
  p_specialties text[],
  p_bio text,
  p_hourly_rate_piasters integer,
  p_consent boolean
) returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_full_name text;
  v_bar_number text;
  v_specialties text[];
  v_bio text;
  v_current_year smallint;
  v_rows_updated integer;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;

  perform 1 from public.profiles as p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;

  if exists (select 1 from public.user_roles as r where r.user_id = v_uid) then
    raise exception 'already_registered';
  end if;

  v_full_name := private.validate_personal_name(p_full_name);

  begin
    v_bar_number := private.validate_license_number(p_bar_registration_number);
  exception when others then
    if sqlerrm = 'invalid_license' then
      raise exception 'invalid_bar_number';
    end if;
    raise;
  end;

  if not exists (select 1 from public.governorates as g
    where g.id = p_governorate_id and g.is_active = true)
     or not exists (select 1 from public.bar_branches as b
    where b.id = p_bar_branch_id and b.is_active = true) then
    raise exception 'unknown_reference';
  end if;

  if p_bar_grade is null or p_bar_grade not in (
    'under_training', 'primary_courts', 'appeal_courts', 'cassation_courts'
  ) then raise exception 'invalid_bar_grade'; end if;

  v_current_year := extract(year from (now() at time zone 'Africa/Cairo'))::smallint;
  if p_bar_first_registration_year is null
     or p_bar_first_registration_year not between 1960 and v_current_year then
    raise exception 'invalid_year';
  end if;

  v_specialties := private.validate_consultant_specialties(p_specialties);
  v_bio := private.validate_consultant_bio(p_bio);

  if p_hourly_rate_piasters is null
     or p_hourly_rate_piasters not between 10000 and 1000000 then
    raise exception 'invalid_rate';
  end if;
  if p_consent is distinct from true then raise exception 'consent_required'; end if;

  update public.profiles as p
  set full_name = v_full_name, governorate_id = p_governorate_id
  where p.id = v_uid;
  get diagnostics v_rows_updated = row_count;
  if v_rows_updated <> 1 then raise exception 'profile_missing'; end if;

  insert into public.user_roles (user_id, role)
  values (v_uid, 'legal_consultant');
  insert into public.consultant_profiles (
    user_id, bar_registration_number, bar_branch_id, bar_grade,
    bar_first_registration_year, bio, hourly_rate_piasters
  ) values (
    v_uid, v_bar_number, p_bar_branch_id, p_bar_grade,
    p_bar_first_registration_year, v_bio, p_hourly_rate_piasters
  );
  insert into public.consultant_specialties (user_id, specialty_code)
  select v_uid, value from pg_catalog.unnest(v_specialties) as u(value);
end;
$$;
revoke all on function private.register_legal_consultant(
  text,smallint,text,smallint,text,smallint,text[],text,integer,boolean
) from public, anon;
grant execute on function private.register_legal_consultant(
  text,smallint,text,smallint,text,smallint,text[],text,integer,boolean
) to authenticated;

create function public.register_legal_consultant(
  p_full_name text,
  p_governorate_id smallint,
  p_bar_registration_number text,
  p_bar_branch_id smallint,
  p_bar_grade text,
  p_bar_first_registration_year smallint,
  p_specialties text[],
  p_bio text,
  p_hourly_rate_piasters integer,
  p_consent boolean
) returns void
language sql
security invoker
set search_path = ''
as $$
  select private.register_legal_consultant(
    p_full_name, p_governorate_id, p_bar_registration_number,
    p_bar_branch_id, p_bar_grade, p_bar_first_registration_year,
    p_specialties, p_bio, p_hourly_rate_piasters, p_consent
  );
$$;
revoke all on function public.register_legal_consultant(
  text,smallint,text,smallint,text,smallint,text[],text,integer,boolean
) from public, anon;
grant execute on function public.register_legal_consultant(
  text,smallint,text,smallint,text,smallint,text[],text,integer,boolean
) to authenticated;

create function private.update_my_consultant_profile(
  p_specialties text[], p_bio text, p_hourly_rate_piasters integer
) returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_specialties text[];
  v_bio text;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles as p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  perform 1 from public.consultant_profiles as c
    where c.user_id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists (select 1 from public.user_roles as r
    where r.user_id = v_uid and r.role = 'legal_consultant') then
    raise exception 'wrong_role';
  end if;

  v_specialties := private.validate_consultant_specialties(p_specialties);
  v_bio := private.validate_consultant_bio(p_bio);
  if p_hourly_rate_piasters is null
     or p_hourly_rate_piasters not between 10000 and 1000000 then
    raise exception 'invalid_rate';
  end if;

  update public.consultant_profiles as c
  set bio = v_bio, hourly_rate_piasters = p_hourly_rate_piasters
  where c.user_id = v_uid;
  delete from public.consultant_specialties as s where s.user_id = v_uid;
  insert into public.consultant_specialties (user_id, specialty_code)
  select v_uid, value from pg_catalog.unnest(v_specialties) as u(value);
end;
$$;
revoke all on function private.update_my_consultant_profile(text[],text,integer)
  from public, anon;
grant execute on function private.update_my_consultant_profile(text[],text,integer)
  to authenticated;

create function public.update_my_consultant_profile(
  p_specialties text[], p_bio text, p_hourly_rate_piasters integer
) returns void
language sql
security invoker
set search_path = ''
as $$
  select private.update_my_consultant_profile(
    p_specialties, p_bio, p_hourly_rate_piasters
  );
$$;
revoke all on function public.update_my_consultant_profile(text[],text,integer)
  from public, anon;
grant execute on function public.update_my_consultant_profile(text[],text,integer)
  to authenticated;

comment on function public.update_my_consultant_profile(text[],text,integer) is
  'Updates specialties, bio, and rate only. Name and bar credentials require a new verification request; Step 14b enforces the post-verification lock.';

alter table public.plans drop constraint plans_audience_check;
alter table public.plans add constraint plans_audience_check
  check (audience in ('practitioner', 'owner', 'consultant'));
alter table public.plans
  add column proposals_included integer not null default 0
  check (proposals_included >= 0);

alter table public.subscriptions
  add column proposals_limit integer not null default 0
  check (proposals_limit >= 0),
  add column proposals_used integer not null default 0,
  add constraint subscriptions_proposals_usage_check check (
    proposals_used >= 0 and proposals_used <= proposals_limit
  );
create index idx_subscriptions_active_proposal_capacity
  on public.subscriptions (user_id, ends_at, id)
  where status = 'active' and proposals_used < proposals_limit;

-- Placeholder consultant catalog. Prices remain zero until commercial approval.
insert into public.plans (
  code, audience, name_ar, name_en, applications_included, duration_days,
  price_piasters, urgent_included, urgent_extra_price_piasters,
  proposals_included, is_active
) values
  ('consultant_pro_month', 'consultant', 'استشاري برو الشهري', 'Consultant Pro Monthly', 0, 30, 0, 0, 0, 30, true),
  ('consultant_premium_month', 'consultant', 'استشاري بريميوم الشهري', 'Consultant Premium Monthly', 0, 30, 0, 0, 0, 100, true)
on conflict (code) do nothing;

create or replace function private.grant_subscription(
  p_user_id uuid, p_plan_code text, p_start timestamptz default now()
) returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_plan public.plans%rowtype;
  v_id uuid;
  v_has_role boolean;
begin
  if p_user_id is null then raise exception 'user_not_found'; end if;
  if p_start is null then raise exception 'invalid_start'; end if;
  select p.* into v_plan from public.plans as p
  where p.code = p_plan_code and p.is_active = true;
  if not found then raise exception 'plan_not_found'; end if;
  perform 1 from public.profiles as p where p.id = p_user_id for update;
  if not found then raise exception 'user_not_found'; end if;
  select exists (
    select 1 from public.user_roles as r
    where r.user_id = p_user_id and (
      (v_plan.audience = 'practitioner' and r.role in ('pharmacist', 'intern'))
      or (v_plan.audience = 'owner' and r.role = 'pharmacy_owner')
      or (v_plan.audience = 'consultant' and r.role = 'legal_consultant')
    )
  ) into v_has_role;
  if not v_has_role then raise exception 'subscription_role_mismatch'; end if;
  insert into public.subscriptions (
    user_id, plan_id, status, applications_limit, applications_used,
    urgent_limit, urgent_used, proposals_limit, proposals_used,
    starts_at, ends_at
  ) values (
    p_user_id, v_plan.id, 'active', v_plan.applications_included, 0,
    v_plan.urgent_included, 0, v_plan.proposals_included, 0,
    p_start, p_start + pg_catalog.make_interval(days => v_plan.duration_days)
  ) returning id into v_id;
  return v_id;
end;
$$;
revoke all on function private.grant_subscription(uuid,text,timestamptz)
  from public, anon, authenticated, service_role;
grant execute on function private.grant_subscription(uuid,text,timestamptz)
  to service_role;
