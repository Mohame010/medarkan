-- 1) Add CV writing and career advice specialties for professional consultations.
insert into public.legal_specialties (code, name_ar, name_en, sort_order, is_active) values
  ('cv_writing', 'عمل سيرة ذاتية (CV)', 'CV Writing', 11, true),
  ('career_advice', 'نصيحة في الكارير', 'Career Advice', 12, true)
on conflict (code) do nothing;

-- 2) Add legal/professional consultation limits to plans and subscriptions.
alter table public.plans add column if not exists legal_consultations_included integer
  not null default 0 check (legal_consultations_included >= 0);
alter table public.subscriptions add column if not exists legal_consultations_limit integer
  not null default 0 check (legal_consultations_limit >= 0);
alter table public.subscriptions add column if not exists legal_consultations_used integer
  not null default 0 check (legal_consultations_used >= 0
    and legal_consultations_used <= legal_consultations_limit);

create or replace function private.set_subscription_career_limit()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  select p.career_consultations_included, p.legal_consultations_included
  into new.career_consultations_limit, new.legal_consultations_limit
  from public.plans p where p.id = new.plan_id;
  return new;
end; $$;

-- Update plan listing RPCs to expose legal_consultations_included/limit/used.
drop function if exists public.list_my_available_plans();
drop function if exists private.list_my_available_plans();
create function private.list_my_available_plans()
returns table(
  code text,
  audience text,
  name_ar text,
  name_en text,
  applications_included integer,
  urgent_included integer,
  proposals_included integer,
  legal_consultations_included integer,
  duration_days integer,
  price_piasters integer
)
language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  return query
  select p.code, p.audience, p.name_ar, p.name_en,
    p.applications_included, p.urgent_included, p.proposals_included,
    p.legal_consultations_included, p.duration_days, p.price_piasters
  from public.plans as p
  where p.is_active = true
    and p.price_piasters > 0
    and exists (
      select 1 from public.user_roles as r
      where r.user_id = v_uid and (
        (p.audience = 'practitioner' and r.role in ('intern', 'pharmacist'))
        or (p.audience = 'owner' and r.role = 'pharmacy_owner')
        or (p.audience = 'consultant' and r.role = 'legal_consultant')
      )
    )
  order by p.audience, p.price_piasters, p.id;
end; $$;
revoke all on function private.list_my_available_plans()
  from public, anon, authenticated, service_role;
grant execute on function private.list_my_available_plans() to authenticated;

create function public.list_my_available_plans()
returns table(
  code text,
  audience text,
  name_ar text,
  name_en text,
  applications_included integer,
  urgent_included integer,
  proposals_included integer,
  legal_consultations_included integer,
  duration_days integer,
  price_piasters integer
)
language sql stable set search_path = '' as $$
  select * from private.list_my_available_plans();
$$;
revoke all on function public.list_my_available_plans()
  from public, anon, authenticated;
grant execute on function public.list_my_available_plans() to authenticated;

drop function if exists public.list_my_active_subscriptions(integer);
drop function if exists private.list_my_active_subscriptions(integer);
create function private.list_my_active_subscriptions(p_limit integer default 20)
returns table(
  subscription_id uuid,
  plan_code text,
  audience text,
  name_ar text,
  name_en text,
  applications_limit integer,
  applications_used integer,
  urgent_limit integer,
  urgent_used integer,
  proposals_limit integer,
  proposals_used integer,
  legal_consultations_limit integer,
  legal_consultations_used integer,
  starts_at timestamptz,
  ends_at timestamptz
)
language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if p_limit < 1 or p_limit > 20 then raise exception 'invalid_limit'; end if;
  return query
  select s.id, p.code, p.audience, p.name_ar, p.name_en,
    s.applications_limit, s.applications_used,
    s.urgent_limit, s.urgent_used,
    s.proposals_limit, s.proposals_used,
    s.legal_consultations_limit, s.legal_consultations_used,
    s.starts_at, s.ends_at
  from public.subscriptions as s
  join public.plans as p on p.id = s.plan_id
  where s.user_id = v_uid and s.status = 'active' and s.ends_at > now()
  order by s.ends_at, s.id
  limit p_limit;
end; $$;
revoke all on function private.list_my_active_subscriptions(integer)
  from public, anon, authenticated, service_role;
grant execute on function private.list_my_active_subscriptions(integer)
  to authenticated;

create function public.list_my_active_subscriptions(p_limit integer default 20)
returns table(
  subscription_id uuid,
  plan_code text,
  audience text,
  name_ar text,
  name_en text,
  applications_limit integer,
  applications_used integer,
  urgent_limit integer,
  urgent_used integer,
  proposals_limit integer,
  proposals_used integer,
  legal_consultations_limit integer,
  legal_consultations_used integer,
  starts_at timestamptz,
  ends_at timestamptz
)
language sql stable set search_path = '' as $$
  select * from private.list_my_active_subscriptions(p_limit);
$$;
revoke all on function public.list_my_active_subscriptions(integer)
  from public, anon, authenticated;
grant execute on function public.list_my_active_subscriptions(integer) to authenticated;

-- 3) Bypass job creation limits when trial_mode_enabled is true.
create or replace function private.create_job(
  p_pharmacy_id uuid, p_title text, p_description text,
  p_target_role text, p_employment_type text, p_area text,
  p_salary_min_piasters integer, p_salary_max_piasters integer,
  p_salary_period text, p_housing_provided boolean,
  p_transport_allowance boolean, p_duration_days integer
) returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_pharmacy public.pharmacies%rowtype;
  v_title text; v_description text; v_target_role text;
  v_employment_type text; v_area text; v_salary_min integer;
  v_salary_max integer; v_salary_period text; v_housing boolean;
  v_transport boolean; v_duration interval; v_job_id uuid;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  select p.* into v_pharmacy from public.pharmacies p
    where p.id = p_pharmacy_id for update;
  if not found or v_pharmacy.owner_id <> v_uid then
    raise exception 'pharmacy_not_found';
  end if;
  if not exists (select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role = 'pharmacy_owner') then
    raise exception 'wrong_role';
  end if;
  if v_pharmacy.status <> 'verified' then
    raise exception 'pharmacy_not_verified';
  end if;
  if v_pharmacy.location is null then
    raise exception 'pharmacy_location_required';
  end if;
  select v.normalized_title, v.normalized_description,
    v.normalized_target_role, v.normalized_employment_type,
    v.normalized_area, v.normalized_salary_min_piasters,
    v.normalized_salary_max_piasters, v.normalized_salary_period,
    v.normalized_housing_provided, v.normalized_transport_allowance
  into v_title, v_description, v_target_role, v_employment_type,
    v_area, v_salary_min, v_salary_max, v_salary_period,
    v_housing, v_transport
  from private.validate_job_payload(
    p_title, p_description, p_target_role, p_employment_type, p_area,
    p_salary_min_piasters, p_salary_max_piasters, p_salary_period,
    p_housing_provided, p_transport_allowance
  ) as v;
  v_duration := private.job_duration_interval(p_duration_days);
  if not private.trial_mode_enabled() then
    if (select count(*) from public.jobs j
        where j.owner_id = v_uid
          and j.created_at > now() - interval '24 hours') >= 10 then
      raise exception 'too_many_jobs_today';
    end if;
    if (select count(*) from public.jobs j
        where j.pharmacy_id = p_pharmacy_id
          and j.status = 'open' and j.expires_at > now()) >= 20 then
      raise exception 'too_many_open_jobs';
    end if;
  end if;
  insert into public.jobs as j (
    pharmacy_id, owner_id, title, description, target_role,
    employment_type, governorate_id, area, salary_min_piasters,
    salary_max_piasters, salary_period, housing_provided,
    transport_allowance, status, expires_at
  ) values (
    p_pharmacy_id, v_uid, v_title, v_description, v_target_role,
    v_employment_type, v_pharmacy.governorate_id, v_area, v_salary_min,
    v_salary_max, v_salary_period, v_housing, v_transport,
    'open', now() + v_duration
  ) returning j.id into v_job_id;
  return v_job_id;
end; $$;

-- 4) Ensure urgent requests never charge or consume subscription credits in trial mode.
create or replace function private.create_urgent_request(
  p_pharmacy_id uuid,p_area text,p_starts_at timestamptz,p_duration_hours integer,
  p_fee_piasters integer,p_contact_phone text default null
) returns table(request_id uuid,status text,payment_status text,payment_reference text,price_piasters integer)
language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_pharmacy public.pharmacies%rowtype;
  v_area text:=pg_catalog.btrim(p_area); v_phone text; v_auth_phone text;
  v_sub public.subscriptions%rowtype; v_constants record; v_price integer; v_id uuid;
  v_plan_price integer; v_free_attempts_used integer; v_daily_used integer;
  v_has_active_plan boolean:=false; v_has_credit boolean:=false;
  v_uses_free_attempt boolean:=false;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select * into v_constants from private.urgent_constants();
  v_price:=v_constants.baseline_price_piasters;
  perform 1 from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles r where r.user_id=v_uid and r.role='pharmacy_owner') then raise exception 'wrong_role'; end if;
  select p.* into v_pharmacy from public.pharmacies p where p.id=p_pharmacy_id for update;
  if not found or v_pharmacy.owner_id<>v_uid then raise exception 'pharmacy_not_found'; end if;
  if v_pharmacy.status<>'verified' then raise exception 'pharmacy_not_verified'; end if;
  if v_pharmacy.location is null then raise exception 'pharmacy_location_required'; end if;
  if v_area is null or char_length(v_area) not between 2 and 80 or v_area~'[[:cntrl:]]' then raise exception 'invalid_area'; end if;
  if p_starts_at is null or p_starts_at<now()+interval '30 minutes' or p_starts_at>now()+interval '48 hours' then raise exception 'invalid_start_time'; end if;
  if p_duration_hours not in (2,4,8,12) then raise exception 'invalid_duration'; end if;
  if p_fee_piasters is null or p_fee_piasters not between 10000 and 500000 then raise exception 'invalid_fee'; end if;
  if exists(select 1 from public.urgent_requests u where u.pharmacy_id=p_pharmacy_id and u.status in ('awaiting_payment','live')) then raise exception 'active_request_exists'; end if;
  select count(*)::integer into v_daily_used from public.urgent_requests u
    where u.owner_id=v_uid and u.created_at>now()-interval '24 hours';
  select u.phone into v_auth_phone from auth.users u where u.id=v_uid;
  v_phone:=private.normalize_egyptian_phone(coalesce(nullif(pg_catalog.btrim(v_auth_phone),''),p_contact_phone));
  if coalesce(nullif(pg_catalog.btrim(v_auth_phone),''),p_contact_phone) is null then raise exception 'contact_phone_required'; end if;
  if v_phone is null then raise exception 'invalid_phone'; end if;
  if private.trial_mode_enabled() then
    v_price := 0;
    v_uses_free_attempt := true;
  else
    select pl.urgent_extra_price_piasters into v_plan_price
    from public.subscriptions s join public.plans pl on pl.id=s.plan_id
    where s.user_id=v_uid and s.status='active' and s.starts_at<=now() and now()<s.ends_at
      and pl.audience='owner' order by s.ends_at,s.id limit 1;
    v_has_active_plan:=found;
    if v_daily_used<v_constants.max_owner_daily and v_has_active_plan then
      select s.* into v_sub from public.subscriptions s join public.plans pl on pl.id=s.plan_id
      where s.user_id=v_uid and s.status='active' and s.starts_at<=now() and now()<s.ends_at
        and s.urgent_used<s.urgent_limit and pl.audience='owner'
        order by s.ends_at,s.id limit 1 for update of s;
      v_has_credit:=found;
    end if;
    if v_has_credit then
      v_price:=0;
    elsif v_has_active_plan then
      v_price:=coalesce(v_plan_price,v_constants.baseline_price_piasters);
    elsif v_daily_used<v_constants.max_owner_daily then
      select count(*)::integer into v_free_attempts_used
      from public.urgent_requests u
      where u.owner_id=v_uid and u.price_piasters=0
        and u.credit_subscription_id is null and u.status<>'cancelled';
      if v_free_attempts_used<private.urgent_free_attempt_limit() then
        v_price:=0;
        v_uses_free_attempt:=true;
      else
        v_price:=v_constants.baseline_price_piasters;
      end if;
    else
      v_price:=v_constants.baseline_price_piasters;
    end if;
    if v_price=0 and not v_uses_free_attempt then
      update public.subscriptions s set urgent_used=s.urgent_used+1 where s.id=v_sub.id;
    end if;
  end if;
  insert into public.urgent_requests(pharmacy_id,owner_id,governorate_id,area,starts_at,
    duration_hours,fee_piasters,status,payment_method,price_piasters,payment_status,
    payment_reference,credit_subscription_id,owner_contact_phone)
  values(p_pharmacy_id,v_uid,v_pharmacy.governorate_id,v_area,p_starts_at,p_duration_hours,
    p_fee_piasters,case when v_price=0 then 'live' else 'awaiting_payment' end,
    case when v_price=0 then 'included' else 'fawaterak' end,v_price,
    case when v_price=0 then 'paid' else 'pending' end,
    case when v_price=0 then case when v_uses_free_attempt then 'free_attempt' else 'included_plan' end else null end,
    case when v_price=0 and not v_uses_free_attempt then v_sub.id else null end,v_phone)
  returning id into v_id;
  return query select u.id,u.status,u.payment_status,u.payment_reference,u.price_piasters
    from public.urgent_requests u where u.id=v_id;
end; $$;

-- 5) Allow pharmacists in legal/professional consultations, support plan limits,
--    and bypass limits when trial_mode_enabled is true.
drop trigger if exists require_legal_request_pharmacy on public.legal_requests;
drop function if exists private.require_legal_request_pharmacy();

create or replace function private.can_requester_create_legal(p_uid uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists(
    select 1 from public.user_roles ur
    where ur.user_id = p_uid and ur.role in ('pharmacy_owner', 'pharmacist')
  ) and (
    exists(
      select 1 from public.pharmacies p
      where p.owner_id = p_uid and p.status = 'verified'
    )
    or exists(
      select 1 from public.verified_credentials vc
      where vc.user_id = p_uid
        and vc.expires_on >= (now() at time zone 'Africa/Cairo')::date
    )
  );
$$;
revoke all on function private.can_requester_create_legal(uuid)
  from public, anon, authenticated;

create or replace function public.get_my_legal_entitlements()
returns table(
  can_create boolean, verified_pharmacies integer,
  requests_remaining_today integer, open_requests_remaining integer,
  direct_remaining_today integer, contact_phone_required boolean
) language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_constants record;
  v_sub_remaining integer;
  v_daily_remaining integer;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.profiles p where p.id = v_uid) then
    raise exception 'profile_missing';
  end if;
  if not exists(
    select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role in ('pharmacy_owner', 'pharmacist')
  ) then
    raise exception 'wrong_role';
  end if;
  if private.trial_mode_enabled() then
    return query select
      private.can_requester_create_legal(v_uid),
      (select count(*)::integer from public.pharmacies p
        where p.owner_id = v_uid and p.status = 'verified'),
      2147483647,
      2147483647,
      2147483647,
      not exists(
        select 1 from auth.users u
        where u.id = v_uid and nullif(pg_catalog.btrim(u.phone), '') is not null
      );
    return;
  end if;
  select * into v_constants from private.legal_request_constants();
  select coalesce(sum(s.legal_consultations_limit - s.legal_consultations_used), 0)::integer
  into v_sub_remaining
  from public.subscriptions s
  join public.plans pl on pl.id = s.plan_id
  where s.user_id = v_uid and s.status = 'active'
    and s.starts_at <= now() and now() < s.ends_at
    and s.legal_consultations_used < s.legal_consultations_limit
    and pl.audience in ('owner', 'practitioner');
  v_daily_remaining := greatest(0, v_constants.owner_daily_limit - (
    select count(*)::integer from public.legal_requests r
    where r.owner_id = v_uid and r.created_at > now() - interval '24 hours'
  ));
  return query select
    private.can_requester_create_legal(v_uid),
    (select count(*)::integer from public.pharmacies p
      where p.owner_id = v_uid and p.status = 'verified'),
    v_daily_remaining + coalesce(v_sub_remaining, 0),
    greatest(0, v_constants.owner_open_limit - (
      select count(*)::integer from public.legal_requests r
      where r.owner_id = v_uid and r.status = 'open'
    )),
    greatest(0, v_constants.direct_daily_limit - (
      select count(*)::integer from public.legal_requests r
      where r.owner_id = v_uid and r.target_consultant_id is not null
        and r.created_at > now() - interval '24 hours'
    )),
    not exists(
      select 1 from auth.users u
      where u.id = v_uid and nullif(pg_catalog.btrim(u.phone), '') is not null
    );
end; $$;

create or replace function public.create_legal_request_draft(
  p_category text,
  p_urgency text,
  p_title text,
  p_description text,
  p_pharmacy_id uuid default null,
  p_target_consultant_id uuid default null,
  p_contact_phone text default null
) returns table(request_id uuid, upload_batch_id uuid)
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_profile public.profiles%rowtype;
  v_pharmacy public.pharmacies%rowtype;
  v_constants record;
  v_sub public.subscriptions%rowtype;
  v_is_owner boolean;
  v_is_pharmacist boolean;
  v_governorate smallint;
  v_title text;
  v_description text;
  v_phone text;
  v_request_id uuid;
  v_batch uuid;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select p.* into v_profile from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  v_is_owner := exists(
    select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role = 'pharmacy_owner'
  );
  v_is_pharmacist := exists(
    select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role = 'pharmacist'
  );
  if not v_is_owner and not v_is_pharmacist then
    raise exception 'wrong_role';
  end if;
  if not private.can_requester_create_legal(v_uid) then
    if v_is_owner and not v_is_pharmacist then
      raise exception 'no_verified_pharmacy';
    else
      raise exception 'not_verified';
    end if;
  end if;
  if not exists(
    select 1 from public.legal_specialties s
    where s.code = p_category and s.is_active
  ) then raise exception 'invalid_category'; end if;
  if p_urgency is null or p_urgency not in ('normal', 'urgent') then
    raise exception 'invalid_urgency';
  end if;
  v_title := private.validate_legal_text(p_title, 5, 100, 'invalid_title');
  v_description := private.validate_legal_text(p_description, 20, 2000, 'invalid_description');

  if p_pharmacy_id is not null then
    select p.* into v_pharmacy from public.pharmacies p
    where p.id = p_pharmacy_id and p.owner_id = v_uid for update;
    if not found or v_pharmacy.status <> 'verified' then
      raise exception 'pharmacy_not_found';
    end if;
    v_governorate := v_pharmacy.governorate_id;
  elsif v_is_pharmacist then
    v_governorate := v_profile.governorate_id;
    if v_governorate is null then
      select g.id into v_governorate from public.governorates g
      where g.is_active order by g.id limit 1;
    end if;
  else
    raise exception 'pharmacy_required';
  end if;

  if p_target_consultant_id is not null and not exists(
    select 1 from public.consultant_profiles cp
    where cp.user_id = p_target_consultant_id and cp.is_listed and not cp.is_suspended
      and private.has_current_consultant_credential(cp.user_id)
  ) then raise exception 'unknown_reference'; end if;

  if not private.trial_mode_enabled() then
    select * into v_constants from private.legal_request_constants();
    if (select count(*) from public.legal_requests r where r.owner_id = v_uid
        and r.created_at > now() - interval '24 hours') >= v_constants.owner_daily_limit then
      select s.* into v_sub
      from public.subscriptions s
      join public.plans pl on pl.id = s.plan_id
      where s.user_id = v_uid and s.status = 'active'
        and s.starts_at <= now() and now() < s.ends_at
        and s.legal_consultations_used < s.legal_consultations_limit
        and (
          (v_is_owner and pl.audience = 'owner')
          or (v_is_pharmacist and pl.audience = 'practitioner')
        )
      order by s.ends_at, s.id limit 1 for update of s;
      if not found then
        raise exception 'too_many_requests_today';
      end if;
      update public.subscriptions s
      set legal_consultations_used = s.legal_consultations_used + 1
      where s.id = v_sub.id;
    end if;
    if (select count(*) from public.legal_requests r
        where r.owner_id = v_uid and r.status = 'open') >= v_constants.owner_open_limit then
      raise exception 'too_many_open_requests';
    end if;
    if p_target_consultant_id is not null and (select count(*) from public.legal_requests r
        where r.owner_id = v_uid and r.target_consultant_id is not null
          and r.created_at > now() - interval '24 hours') >= v_constants.direct_daily_limit then
      raise exception 'too_many_direct_inquiries';
    end if;
  end if;

  v_phone := private.legal_phone(v_uid, p_contact_phone);
  insert into public.legal_requests(
    owner_id, pharmacy_id, target_consultant_id, category, urgency, title,
    description, governorate_id, owner_contact_phone
  ) values(
    v_uid, p_pharmacy_id, p_target_consultant_id, p_category, p_urgency,
    v_title, v_description, v_governorate, v_phone
  )
  returning id, legal_requests.upload_batch_id into v_request_id, v_batch;
  insert into public.legal_request_audit(request_id, actor_id, action)
  values(v_request_id, v_uid, 'created');
  return query select v_request_id, v_batch;
end; $$;

create or replace function public.publish_legal_request(p_request_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_request public.legal_requests%rowtype;
  v_constants record;
  v_count integer;
  v_bad boolean;
  v_gap boolean;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(
    select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role in ('pharmacy_owner', 'pharmacist')
  ) then raise exception 'wrong_role'; end if;
  if not private.can_requester_create_legal(v_uid) then
    raise exception 'not_verified';
  end if;
  select r.* into v_request from public.legal_requests r
  where r.id = p_request_id and r.owner_id = v_uid for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status <> 'draft' then raise exception 'invalid_state'; end if;
  if v_request.pharmacy_id is not null and not exists(
    select 1 from public.pharmacies p
    where p.id = v_request.pharmacy_id and p.owner_id = v_uid and p.status = 'verified'
  ) then
    raise exception 'pharmacy_not_found';
  end if;
  if v_request.target_consultant_id is not null and not exists(
    select 1 from public.consultant_profiles cp
    where cp.user_id = v_request.target_consultant_id and cp.is_listed and not cp.is_suspended
      and private.has_current_consultant_credential(cp.user_id)
  ) then raise exception 'unknown_reference'; end if;
  select * into v_constants from private.legal_request_constants();
  if not private.trial_mode_enabled() then
    if (select count(*) from public.legal_requests r
        where r.owner_id = v_uid and r.status = 'open') >= v_constants.owner_open_limit then
      raise exception 'too_many_open_requests';
    end if;
  end if;
  select count(*)::integer,
    coalesce(bool_or(coalesce(o.metadata->>'mimetype', '') <> 'image/jpeg'), false)
  into v_count, v_bad from storage.objects o
  where o.bucket_id = 'pharmacist-verification'
    and o.name ~ ('^' || v_uid::text || '/' || v_request.upload_batch_id::text || '/page-[1-8]\.jpg$');
  select exists(
    select 1 from generate_series(1, 8) n
    where exists(select 1 from storage.objects o where o.bucket_id = 'pharmacist-verification'
      and o.name = v_uid::text || '/' || v_request.upload_batch_id::text || '/page-' || n || '.jpg')
      and exists(select 1 from generate_series(1, n - 1) prior
        where not exists(select 1 from storage.objects o where o.bucket_id = 'pharmacist-verification'
          and o.name = v_uid::text || '/' || v_request.upload_batch_id::text || '/page-' || prior || '.jpg'))
  ) into v_gap;
  if v_bad or v_gap then raise exception 'missing_files'; end if;
  update public.legal_requests r
  set status = 'open', attachment_count = v_count,
    published_at = now(), expires_at = now() + v_constants.open_window
  where r.id = p_request_id;
  insert into public.legal_request_audit(request_id, actor_id, action, data)
  values(p_request_id, v_uid, 'published', jsonb_build_object('attachment_count', v_count));
end; $$;

create or replace function public.cancel_legal_request(p_request_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid()); v_request public.legal_requests%rowtype;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id = v_uid and ur.role in ('pharmacy_owner', 'pharmacist')) then
    raise exception 'wrong_role';
  end if;
  select r.* into v_request from public.legal_requests r where r.id = p_request_id and r.owner_id = v_uid for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status not in ('draft', 'open') then raise exception 'invalid_state'; end if;
  update public.legal_requests r set status = 'cancelled' where r.id = p_request_id;
  update public.legal_proposals p set status = 'rejected'
    where p.request_id = p_request_id and p.status = 'submitted';
  insert into public.legal_request_audit(request_id, actor_id, action) values(p_request_id, v_uid, 'cancelled');
end; $$;

create or replace function public.my_legal_requests(
  p_status text default null, p_limit integer default 20,
  p_after_created_at timestamptz default null, p_after_id uuid default null
) returns table(
  request_id uuid, category text, urgency text, title text, description text,
  governorate_id smallint, status text, pharmacy_id uuid, target_consultant_id uuid,
  attachment_count smallint, published_at timestamptz, expires_at timestamptz,
  matched_at timestamptz, completed_at timestamptz, created_at timestamptz
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id = v_uid and ur.role in ('pharmacy_owner', 'pharmacist')) then
    raise exception 'wrong_role';
  end if;
  if p_status is not null and p_status not in ('draft', 'open', 'matched', 'completed', 'cancelled', 'expired') then
    raise exception 'invalid_filter';
  end if;
  if p_limit is null or p_limit not between 1 and 100 or (p_after_created_at is null) <> (p_after_id is null) then
    raise exception 'invalid_filter';
  end if;
  return query select r.id, r.category, r.urgency, r.title, r.description, r.governorate_id,
    r.status, r.pharmacy_id, r.target_consultant_id, r.attachment_count, r.published_at,
    r.expires_at, r.matched_at, r.completed_at, r.created_at
  from public.legal_requests r where r.owner_id = v_uid
    and (p_status is null or r.status = p_status)
    and (p_after_created_at is null or (r.created_at, r.id) < (p_after_created_at, p_after_id))
  order by r.created_at desc, r.id desc limit p_limit;
end; $$;

create or replace function public.owner_list_proposals(
  p_request_id uuid, p_limit integer default 20,
  p_after_created_at timestamptz default null, p_after_id uuid default null
) returns table(
  proposal_id uuid, status text, message text, full_name text,
  years_since_first_registration integer, rating_avg numeric, rating_count integer,
  is_new boolean, rate_snapshot_piasters integer, specialties jsonb, created_at timestamptz
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id = v_uid and ur.role in ('pharmacy_owner', 'pharmacist')) then
    raise exception 'wrong_role';
  end if;
  if not exists(select 1 from public.legal_requests r where r.id = p_request_id and r.owner_id = v_uid) then
    raise exception 'request_not_found';
  end if;
  if p_limit is null or p_limit not between 1 and 100 or (p_after_created_at is null) <> (p_after_id is null) then
    raise exception 'invalid_filter';
  end if;
  return query select p.id, p.status, p.message, p.consultant_snapshot->>'full_name',
    (p.consultant_snapshot->>'years_since_first_registration')::integer,
    (p.consultant_snapshot->>'rating_avg')::numeric,
    (p.consultant_snapshot->>'rating_count')::integer,
    cp.first_verified_at >= now() - interval '7 days', p.rate_snapshot_piasters,
    p.consultant_snapshot->'specialties', p.created_at
  from public.legal_proposals p join public.consultant_profiles cp on cp.user_id = p.consultant_id
  where p.request_id = p_request_id
    and (p_after_created_at is null or (p.created_at, p.id) < (p_after_created_at, p_after_id))
  order by p.created_at desc, p.id desc limit p_limit;
end; $$;

create or replace function public.shortlist_legal_proposal(p_proposal_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_request_id uuid;
  v_request public.legal_requests%rowtype;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(
    select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role in ('pharmacy_owner', 'pharmacist')
  ) then raise exception 'wrong_role'; end if;
  select p.request_id into v_request_id
  from public.legal_proposals p where p.id = p_proposal_id;
  if not found then raise exception 'proposal_not_found'; end if;
  select r.* into v_request
  from public.legal_requests r
  where r.id = v_request_id and r.owner_id = v_uid
  for update;
  if not found then raise exception 'proposal_not_found'; end if;
  if v_request.status <> 'open' then raise exception 'request_not_open'; end if;
  if v_request.expires_at <= now() then raise exception 'request_expired'; end if;
  update public.legal_proposals p
  set status = 'shortlisted'
  where p.id = p_proposal_id
    and p.request_id = v_request_id
    and p.status = 'submitted';
  if not found then raise exception 'invalid_proposal'; end if;
end; $$;

create or replace function public.choose_legal_proposal(p_proposal_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_request_id uuid;
  v_request public.legal_requests%rowtype;
  v_consultant_id uuid;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(
    select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role in ('pharmacy_owner', 'pharmacist')
  ) then raise exception 'wrong_role'; end if;
  select p.request_id, p.consultant_id into v_request_id, v_consultant_id
  from public.legal_proposals p where p.id = p_proposal_id;
  if not found then raise exception 'proposal_not_found'; end if;
  select r.* into v_request
  from public.legal_requests r
  where r.id = v_request_id and r.owner_id = v_uid
  for update;
  if not found then raise exception 'proposal_not_found'; end if;
  if v_request.status <> 'open' then raise exception 'request_not_open'; end if;
  if v_request.expires_at <= now() then raise exception 'request_expired'; end if;
  perform 1 from public.legal_proposals p
  where p.id = p_proposal_id
    and p.request_id = v_request_id
    and p.status in ('submitted', 'shortlisted')
  for update;
  if not found then raise exception 'invalid_proposal'; end if;
  update public.legal_proposals p
  set status = case when p.id = p_proposal_id then 'chosen' else 'rejected' end
  where p.request_id = v_request_id
    and p.status in ('submitted', 'shortlisted');
  update public.legal_requests r
  set status = 'matched', matched_proposal_id = p_proposal_id, matched_at = now()
  where r.id = v_request_id;
  insert into public.legal_request_audit(request_id, actor_id, action, data)
  values(v_request_id, v_uid, 'matched', jsonb_build_object('proposal_id', p_proposal_id));
  insert into public.notifications(user_id, event_type, entity_id, event_key, data)
  values(
    v_consultant_id,
    'legal_proposal_chosen',
    v_request_id,
    'legal_proposal_chosen:' || v_request_id::text || ':' || p_proposal_id::text,
    jsonb_build_object('request_id', v_request_id, 'proposal_id', p_proposal_id)
  ) on conflict (event_key) do nothing;
end; $$;

create or replace function public.mark_legal_completed(p_request_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid()); v_status text;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id = v_uid and ur.role in ('pharmacy_owner', 'pharmacist')) then
    raise exception 'wrong_role';
  end if;
  select r.status into v_status from public.legal_requests r
    where r.id = p_request_id and r.owner_id = v_uid for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_status <> 'matched' then raise exception 'invalid_state'; end if;
  update public.legal_requests r set status = 'completed', completed_at = now() where r.id = p_request_id;
  insert into public.legal_request_audit(request_id, actor_id, action) values(p_request_id, v_uid, 'completed');
end; $$;

create or replace function public.submit_legal_review(p_request_id uuid, p_stars integer, p_comment text default null)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid()); v_request public.legal_requests%rowtype; v_consultant uuid; v_comment text;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id = v_uid and ur.role in ('pharmacy_owner', 'pharmacist')) then
    raise exception 'wrong_role';
  end if;
  if p_stars is null or p_stars not between 1 and 5 then raise exception 'invalid_stars'; end if;
  if p_comment is null then v_comment := '';
  else v_comment := private.validate_legal_text(p_comment, 0, 800, 'invalid_comment'); end if;
  select r.* into v_request from public.legal_requests r where r.id = p_request_id and r.owner_id = v_uid for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status <> 'completed' then raise exception 'review_not_allowed'; end if;
  select p.consultant_id into v_consultant from public.legal_proposals p where p.id = v_request.matched_proposal_id;
  insert into public.legal_reviews(request_id, consultant_id, owner_id, stars, comment)
    values(p_request_id, v_consultant, v_uid, p_stars, v_comment);
exception when unique_violation then raise exception 'already_reviewed';
end; $$;
