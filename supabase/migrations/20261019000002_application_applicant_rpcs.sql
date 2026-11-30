-- Step 9a applicant RPCs. Mutation lock order is profile, pharmacy, job,
-- subscription, then application. Identifiers may be read before locking, but
-- ownership, visibility, state, and capacity are revalidated under the locks.

create function private.application_quota_constants()
returns table (
  free_limit integer,
  free_window interval,
  free_window_days integer,
  hard_limit integer,
  hard_window interval
)
language sql
immutable
security definer
set search_path = ''
as $$
  select 3, interval '7 days', 7, 20, interval '24 hours';
$$;

revoke all on function private.application_quota_constants()
  from public, anon, authenticated;

create function private.grant_subscription(
  p_user_id uuid,
  p_plan_code text,
  p_start timestamptz default now()
) returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_plan public.plans%rowtype;
  v_subscription_id uuid;
begin
  if p_user_id is null then
    raise exception 'user_not_found';
  end if;
  if p_start is null then
    raise exception 'invalid_start';
  end if;

  select pl.* into v_plan
  from public.plans as pl
  where pl.code = p_plan_code
    and pl.audience = 'practitioner'
    and pl.is_active = true;
  if not found then
    raise exception 'plan_not_found';
  end if;

  perform 1
  from public.profiles as pr
  where pr.id = p_user_id
  for update;
  if not found then
    raise exception 'user_not_found';
  end if;

  select pl.* into v_plan
  from public.plans as pl
  where pl.id = v_plan.id
    and pl.audience = 'practitioner'
    and pl.is_active = true;
  if not found then
    raise exception 'plan_not_found';
  end if;

  insert into public.subscriptions as s (
    user_id, plan_id, status, applications_limit, applications_used,
    starts_at, ends_at
  ) values (
    p_user_id, v_plan.id, 'active', v_plan.applications_included, 0,
    p_start,
    p_start + pg_catalog.make_interval(days => v_plan.duration_days)
  ) returning s.id into v_subscription_id;

  return v_subscription_id;
end;
$$;

revoke all on function private.grant_subscription(uuid,text,timestamptz)
  from public, anon, authenticated, service_role;
grant usage on schema private to service_role;
grant execute on function private.grant_subscription(uuid,text,timestamptz)
  to service_role;

create function private.get_my_entitlements()
returns table (
  can_apply boolean,
  credential_kind text,
  free_limit integer,
  free_window_days integer,
  free_used integer,
  free_remaining integer,
  free_resets_at timestamptz,
  subscription_remaining bigint,
  subscription_ends_at timestamptz,
  total_remaining bigint
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_now timestamptz := now();
  v_today date := (now() at time zone 'Africa/Cairo')::date;
  v_constants record;
begin
  if v_uid is null then
    raise exception 'unauthorized';
  end if;

  select q.* into v_constants
  from private.application_quota_constants() as q;

  return query
  with credential as (
    select vc.kind, vc.expires_on
    from public.verified_credentials as vc
    where vc.user_id = v_uid
  ),
  free_usage as (
    select count(*)::integer as used,
      min(a.created_at) + v_constants.free_window as resets_at
    from public.applications as a
    where a.applicant_id = v_uid
      and a.quota_source = 'free'
      and a.created_at > v_now - v_constants.free_window
  ),
  subscription_usage as (
    select coalesce(sum(s.applications_limit - s.applications_used), 0)::bigint
        as remaining,
      min(s.ends_at) filter (
        where s.applications_used < s.applications_limit
      ) as first_end
    from public.subscriptions as s
    where s.user_id = v_uid
      and s.status = 'active'
      and s.starts_at <= v_now
      and v_now < s.ends_at
      and s.applications_used < s.applications_limit
  )
  select coalesce(c.expires_on >= v_today, false),
    c.kind,
    v_constants.free_limit,
    v_constants.free_window_days,
    f.used,
    greatest(0, v_constants.free_limit - f.used),
    f.resets_at,
    su.remaining,
    su.first_end,
    greatest(0, v_constants.free_limit - f.used)::bigint + su.remaining
  from free_usage as f
  cross join subscription_usage as su
  left join credential as c on true;
end;
$$;

revoke all on function private.get_my_entitlements()
  from public, anon, authenticated;
grant execute on function private.get_my_entitlements() to authenticated;

create function public.get_my_entitlements()
returns table (
  can_apply boolean,
  credential_kind text,
  free_limit integer,
  free_window_days integer,
  free_used integer,
  free_remaining integer,
  free_resets_at timestamptz,
  subscription_remaining bigint,
  subscription_ends_at timestamptz,
  total_remaining bigint
)
language sql
stable
security invoker
set search_path = ''
as $$
  select e.can_apply, e.credential_kind, e.free_limit,
    e.free_window_days, e.free_used, e.free_remaining,
    e.free_resets_at, e.subscription_remaining,
    e.subscription_ends_at, e.total_remaining
  from private.get_my_entitlements() as e;
$$;

revoke all on function public.get_my_entitlements()
  from public, anon, authenticated;
grant execute on function public.get_my_entitlements() to authenticated;

create function private.apply_to_job(
  p_job_id uuid,
  p_consent_share boolean,
  p_contact_phone text default null
) returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_now timestamptz := now();
  v_today date := (now() at time zone 'Africa/Cairo')::date;
  v_profile public.profiles%rowtype;
  v_credential public.verified_credentials%rowtype;
  v_practitioner public.practitioner_details%rowtype;
  v_pharmacy public.pharmacies%rowtype;
  v_job public.jobs%rowtype;
  v_subscription public.subscriptions%rowtype;
  v_constants record;
  v_pharmacy_id uuid;
  v_auth_phone text;
  v_phone text;
  v_free_used integer;
  v_recent_count integer;
  v_quota_source text;
  v_subscription_id uuid;
  v_application_id uuid;
  v_governorate_name_ar text;
  v_governorate_name_en text;
begin
  if v_uid is null then
    raise exception 'unauthorized';
  end if;

  select pr.* into v_profile
  from public.profiles as pr
  where pr.id = v_uid
  for update;
  if not found then
    raise exception 'profile_missing';
  end if;

  if p_consent_share is distinct from true then
    raise exception 'consent_required';
  end if;

  select vc.* into v_credential
  from public.verified_credentials as vc
  where vc.user_id = v_uid;
  if not found then
    raise exception 'not_verified';
  end if;
  if v_credential.expires_on < v_today then
    raise exception 'credential_expired';
  end if;

  select j.pharmacy_id into v_pharmacy_id
  from public.jobs as j
  where j.id = p_job_id;
  if not found then
    raise exception 'job_not_found';
  end if;

  select p.* into v_pharmacy
  from public.pharmacies as p
  where p.id = v_pharmacy_id
  for update;
  if not found then
    raise exception 'job_not_found';
  end if;

  select j.* into v_job
  from public.jobs as j
  where j.id = p_job_id
  for update;
  if not found
     or v_job.pharmacy_id <> v_pharmacy.id
     or v_job.status <> 'open'
     or v_job.expires_at <= v_now
     or v_pharmacy.status <> 'verified'
     or v_pharmacy.location is null then
    raise exception 'job_not_found';
  end if;

  if v_job.owner_id = v_uid then
    raise exception 'cannot_apply_own';
  end if;

  if v_job.target_role <> 'both'
     and v_job.target_role <> v_credential.kind then
    raise exception 'role_mismatch';
  end if;

  if exists (
    select 1
    from public.applications as a
    where a.job_id = p_job_id and a.applicant_id = v_uid
  ) then
    raise exception 'already_applied';
  end if;

  select q.* into v_constants
  from private.application_quota_constants() as q;

  select count(*)::integer into v_recent_count
  from public.applications as a
  where a.applicant_id = v_uid
    and a.created_at > v_now - v_constants.hard_window;
  if v_recent_count >= v_constants.hard_limit then
    raise exception 'too_many_applications_today';
  end if;

  select nullif(pg_catalog.btrim(u.phone), '') into v_auth_phone
  from auth.users as u
  where u.id = v_uid;
  if v_auth_phone is null then
    if p_contact_phone is null or pg_catalog.btrim(p_contact_phone) = '' then
      raise exception 'contact_phone_required';
    end if;
    v_phone := private.normalize_egyptian_phone(p_contact_phone);
  else
    v_phone := private.normalize_egyptian_phone(v_auth_phone);
  end if;
  if v_phone is null then
    raise exception 'invalid_phone';
  end if;

  select count(*)::integer into v_free_used
  from public.applications as a
  where a.applicant_id = v_uid
    and a.quota_source = 'free'
    and a.created_at > v_now - v_constants.free_window;

  if v_free_used < v_constants.free_limit then
    v_quota_source := 'free';
    v_subscription_id := null;
  else
    select s.* into v_subscription
    from public.subscriptions as s
    where s.user_id = v_uid
      and s.status = 'active'
      and s.starts_at <= v_now
      and v_now < s.ends_at
      and s.applications_used < s.applications_limit
    order by s.ends_at, s.id
    limit 1
    for update;
    if not found then
      raise exception 'quota_exhausted';
    end if;

    update public.subscriptions as s
    set applications_used = s.applications_used + 1
    where s.id = v_subscription.id
      and s.status = 'active'
      and s.starts_at <= v_now
      and v_now < s.ends_at
      and s.applications_used < s.applications_limit
    returning s.id into v_subscription_id;
    if not found then
      raise exception 'quota_exhausted';
    end if;
    v_quota_source := 'subscription';
  end if;

  select pd.* into v_practitioner
  from public.practitioner_details as pd
  where pd.user_id = v_uid;

  select g.name_ar, g.name_en
  into v_governorate_name_ar, v_governorate_name_en
  from public.governorates as g
  where g.id = v_job.governorate_id;

  begin
    insert into public.applications as a (
      job_id, applicant_id, pharmacy_id, owner_id, status,
      quota_source, subscription_id, applicant_snapshot, job_snapshot,
      consented_at, status_changed_at, created_at, updated_at
    ) values (
      v_job.id, v_uid, v_pharmacy.id, v_job.owner_id, 'submitted',
      v_quota_source, v_subscription_id,
      pg_catalog.jsonb_build_object(
        'full_name', v_profile.full_name,
        'kind', v_credential.kind,
        'governorate_id', v_profile.governorate_id,
        'university_id', v_practitioner.university_id,
        'graduation_year', v_practitioner.graduation_year,
        'contact_phone', v_phone
      ),
      pg_catalog.jsonb_build_object(
        'title', v_job.title,
        'pharmacy_name', v_pharmacy.name,
        'governorate_id', v_job.governorate_id,
        'governorate_name_ar', v_governorate_name_ar,
        'governorate_name_en', v_governorate_name_en
      ),
      v_now, v_now, v_now, v_now
    ) returning a.id into v_application_id;
  exception when unique_violation then
    raise exception 'already_applied';
  end;

  return v_application_id;
end;
$$;

revoke all on function private.apply_to_job(uuid,boolean,text)
  from public, anon, authenticated;
grant execute on function private.apply_to_job(uuid,boolean,text)
  to authenticated;

create function public.apply_to_job(
  p_job_id uuid,
  p_consent_share boolean,
  p_contact_phone text default null
) returns uuid
language sql
security invoker
set search_path = ''
as $$
  select private.apply_to_job(p_job_id, p_consent_share, p_contact_phone);
$$;

revoke all on function public.apply_to_job(uuid,boolean,text)
  from public, anon, authenticated;
grant execute on function public.apply_to_job(uuid,boolean,text)
  to authenticated;

create function private.withdraw_application(p_application_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_application public.applications%rowtype;
begin
  if v_uid is null then
    raise exception 'unauthorized';
  end if;

  perform 1
  from public.profiles as p
  where p.id = v_uid
  for update;
  if not found then
    raise exception 'profile_missing';
  end if;

  select a.* into v_application
  from public.applications as a
  where a.id = p_application_id
    and a.applicant_id = v_uid
  for update;
  if not found then
    raise exception 'application_not_found';
  end if;

  if v_application.status not in ('submitted', 'shortlisted') then
    raise exception 'invalid_state';
  end if;

  update public.applications as a
  set status = 'withdrawn', status_changed_at = now()
  where a.id = v_application.id;
end;
$$;

revoke all on function private.withdraw_application(uuid)
  from public, anon, authenticated;
grant execute on function private.withdraw_application(uuid) to authenticated;

create function public.withdraw_application(p_application_id uuid)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.withdraw_application(p_application_id);
$$;

revoke all on function public.withdraw_application(uuid)
  from public, anon, authenticated;
grant execute on function public.withdraw_application(uuid) to authenticated;

create function private.my_applications(
  p_status text default null,
  p_limit integer default 20,
  p_after_created_at timestamptz default null,
  p_after_id uuid default null
) returns table (
  application_id uuid,
  job_id uuid,
  status text,
  job_title text,
  pharmacy_name text,
  governorate_id smallint,
  governorate_name_ar text,
  governorate_name_en text,
  created_at timestamptz,
  status_changed_at timestamptz,
  is_job_available boolean
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_limit integer := least(50, greatest(1, coalesce(p_limit, 20)));
begin
  if v_uid is null then
    raise exception 'unauthorized';
  end if;
  if p_status is not null
     and p_status not in ('submitted', 'shortlisted', 'rejected', 'hired', 'withdrawn') then
    raise exception 'invalid_filter';
  end if;
  if (p_after_created_at is null) <> (p_after_id is null) then
    raise exception 'invalid_filter';
  end if;

  return query
  select a.id,
    a.job_id,
    a.status,
    a.job_snapshot ->> 'title',
    a.job_snapshot ->> 'pharmacy_name',
    (a.job_snapshot ->> 'governorate_id')::smallint,
    a.job_snapshot ->> 'governorate_name_ar',
    a.job_snapshot ->> 'governorate_name_en',
    a.created_at,
    a.status_changed_at,
    exists (
      select 1
      from public.jobs as j
      join public.pharmacies as p on p.id = j.pharmacy_id
      where j.id = a.job_id
        and j.status = 'open'
        and j.expires_at > now()
        and p.status = 'verified'
        and p.location is not null
    )
  from public.applications as a
  where a.applicant_id = v_uid
    and (p_status is null or a.status = p_status)
    and (p_after_id is null
      or (a.created_at, a.id) < (p_after_created_at, p_after_id))
  order by a.created_at desc, a.id desc
  limit v_limit;
end;
$$;

revoke all on function private.my_applications(text,integer,timestamptz,uuid)
  from public, anon, authenticated;
grant execute on function private.my_applications(text,integer,timestamptz,uuid)
  to authenticated;

create function public.my_applications(
  p_status text default null,
  p_limit integer default 20,
  p_after_created_at timestamptz default null,
  p_after_id uuid default null
) returns table (
  application_id uuid,
  job_id uuid,
  status text,
  job_title text,
  pharmacy_name text,
  governorate_id smallint,
  governorate_name_ar text,
  governorate_name_en text,
  created_at timestamptz,
  status_changed_at timestamptz,
  is_job_available boolean
)
language sql
stable
security invoker
set search_path = ''
as $$
  select a.application_id, a.job_id, a.status, a.job_title,
    a.pharmacy_name, a.governorate_id, a.governorate_name_ar,
    a.governorate_name_en, a.created_at, a.status_changed_at,
    a.is_job_available
  from private.my_applications(
    p_status, p_limit, p_after_created_at, p_after_id
  ) as a;
$$;

revoke all on function public.my_applications(text,integer,timestamptz,uuid)
  from public, anon, authenticated;
grant execute on function public.my_applications(text,integer,timestamptz,uuid)
  to authenticated;
