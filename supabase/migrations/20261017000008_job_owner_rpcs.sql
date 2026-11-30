-- Step 8a owner RPCs. Mutation lock order: profile, pharmacy, job.

create function private.job_contains_contact_info(p_text text)
returns boolean
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_text text := private.clean_text(coalesce(p_text, ''));
  v_compact text;
begin
  v_compact := pg_catalog.regexp_replace(v_text, '[[:space:].()\-]+', '', 'g');
  return v_text ~ '[0-9]{8,}'
    or v_compact ~ '(\+?20|0020|0)?1[0125][0-9]{8}'
    or pg_catalog.lower(v_text) like '%http%'
    or pg_catalog.lower(v_text) like '%www.%'
    or pg_catalog.lower(v_text) like '%t.me%'
    or pg_catalog.lower(v_text) like '%wa.me%'
    or pg_catalog.lower(v_text) like '%.com%'
    or v_text ~ '@[[:alnum:]_]{2,}';
end;
$$;
revoke all on function private.job_contains_contact_info(text)
  from public, anon, authenticated;

create function private.validate_job_payload(
  p_title text, p_description text, p_target_role text,
  p_employment_type text, p_area text,
  p_salary_min_piasters integer, p_salary_max_piasters integer,
  p_salary_period text, p_housing_provided boolean,
  p_transport_allowance boolean
) returns table (
  normalized_title text, normalized_description text,
  normalized_target_role text, normalized_employment_type text,
  normalized_area text, normalized_salary_min_piasters integer,
  normalized_salary_max_piasters integer, normalized_salary_period text,
  normalized_housing_provided boolean,
  normalized_transport_allowance boolean
) language plpgsql immutable set search_path = '' as $$
declare
  v_title text;
  v_description text;
  v_area text;
begin
  if p_title is null
     or p_title ~ E'[\u0000-\u001F\u007F-\u009F]' then
    raise exception 'invalid_title';
  end if;
  v_title := private.clean_text(p_title);
  if char_length(v_title) not between 5 and 100 then
    raise exception 'invalid_title';
  end if;

  if p_description is null
     or p_description ~ E'[\u0000-\u001F\u007F-\u009F]' then
    raise exception 'invalid_description';
  end if;
  v_description := private.clean_text(p_description);
  if char_length(v_description) not between 20 and 2000 then
    raise exception 'invalid_description';
  end if;

  if p_area is not null then
    if p_area ~ E'[\u0000-\u001F\u007F-\u009F]' then
      raise exception 'invalid_area';
    end if;
    v_area := private.clean_text(p_area);
    if char_length(v_area) not between 2 and 80 then
      raise exception 'invalid_area';
    end if;
  end if;

  if private.job_contains_contact_info(v_title)
     or private.job_contains_contact_info(v_description)
     or private.job_contains_contact_info(v_area) then
    raise exception 'contact_info_not_allowed';
  end if;

  if p_target_role is null
     or p_target_role not in ('pharmacist', 'intern', 'both') then
    raise exception 'invalid_target_role';
  end if;
  if p_employment_type is null
     or p_employment_type not in ('full_time', 'part_time', 'shift') then
    raise exception 'invalid_employment_type';
  end if;

  if (p_salary_min_piasters is not null and
        p_salary_min_piasters not between 1 and 100000000)
     or (p_salary_max_piasters is not null and
        p_salary_max_piasters not between 1 and 100000000)
     or (p_salary_min_piasters is not null
        and p_salary_max_piasters is not null
        and p_salary_min_piasters > p_salary_max_piasters)
     or (p_salary_min_piasters is null
        and p_salary_max_piasters is null
        and p_salary_period is not null)
     or ((p_salary_min_piasters is not null
          or p_salary_max_piasters is not null)
        and (p_salary_period is null
          or p_salary_period not in ('month', 'shift'))) then
    raise exception 'invalid_salary';
  end if;

  return query select v_title, v_description, p_target_role,
    p_employment_type, v_area, p_salary_min_piasters,
    p_salary_max_piasters, p_salary_period,
    coalesce(p_housing_provided, false),
    coalesce(p_transport_allowance, false);
end;
$$;
revoke all on function private.validate_job_payload(
  text,text,text,text,text,integer,integer,text,boolean,boolean
) from public, anon, authenticated;

create function private.make_egypt_location(
  p_lat double precision, p_lng double precision
) returns extensions.geography
language plpgsql
immutable
set search_path = ''
as $$
begin
  if p_lat is null or p_lng is null
     or p_lat not between 21.5 and 31.9
     or p_lng not between 24.5 and 36.9 then
    raise exception 'invalid_location';
  end if;
  return extensions.st_setsrid(
    extensions.st_makepoint(p_lng, p_lat), 4326
  )::extensions.geography;
end;
$$;
revoke all on function private.make_egypt_location(double precision,double precision)
  from public, anon, authenticated;

create function private.job_duration_interval(p_duration_days integer)
returns interval
language plpgsql
immutable
set search_path = ''
as $$
begin
  if p_duration_days is null
     or p_duration_days not in (7, 14, 30) then
    raise exception 'invalid_duration';
  end if;
  return pg_catalog.make_interval(days => p_duration_days);
end;
$$;
revoke all on function private.job_duration_interval(integer)
  from public, anon, authenticated;

create function private.set_pharmacy_location(
  p_pharmacy_id uuid, p_lat double precision, p_lng double precision
) returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_pharmacy public.pharmacies%rowtype;
  v_location extensions.geography;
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
  if v_pharmacy.status = 'verified' and v_pharmacy.location is not null then
    raise exception 'location_locked';
  end if;
  v_location := private.make_egypt_location(p_lat, p_lng);
  update public.pharmacies as p set location = v_location
    where p.id = p_pharmacy_id;
end;
$$;
revoke all on function private.set_pharmacy_location(uuid,double precision,double precision)
  from public, anon, authenticated;
grant execute on function private.set_pharmacy_location(uuid,double precision,double precision)
  to authenticated;
create function public.set_pharmacy_location(
  p_pharmacy_id uuid, p_lat double precision, p_lng double precision
) returns void language sql security invoker set search_path = '' as $$
  select private.set_pharmacy_location(p_pharmacy_id, p_lat, p_lng);
$$;
revoke all on function public.set_pharmacy_location(uuid,double precision,double precision)
  from public, anon, authenticated;
grant execute on function public.set_pharmacy_location(uuid,double precision,double precision)
  to authenticated;

create function private.create_job(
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
end;
$$;
revoke all on function private.create_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,integer
) from public, anon, authenticated;
grant execute on function private.create_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,integer
) to authenticated;
create function public.create_job(
  p_pharmacy_id uuid, p_title text, p_description text,
  p_target_role text, p_employment_type text, p_area text,
  p_salary_min_piasters integer, p_salary_max_piasters integer,
  p_salary_period text, p_housing_provided boolean,
  p_transport_allowance boolean, p_duration_days integer
) returns uuid language sql security invoker set search_path = '' as $$
  select private.create_job(p_pharmacy_id, p_title, p_description,
    p_target_role, p_employment_type, p_area, p_salary_min_piasters,
    p_salary_max_piasters, p_salary_period, p_housing_provided,
    p_transport_allowance, p_duration_days);
$$;
revoke all on function public.create_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,integer
) from public, anon, authenticated;
grant execute on function public.create_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,integer
) to authenticated;

create function private.update_job(
  p_job_id uuid, p_title text, p_description text, p_target_role text,
  p_employment_type text, p_area text, p_salary_min_piasters integer,
  p_salary_max_piasters integer, p_salary_period text,
  p_housing_provided boolean, p_transport_allowance boolean
) returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_pharmacy_id uuid; v_pharmacy public.pharmacies%rowtype;
  v_job public.jobs%rowtype; v_title text; v_description text;
  v_target_role text; v_employment_type text; v_area text;
  v_salary_min integer; v_salary_max integer; v_salary_period text;
  v_housing boolean; v_transport boolean;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select j.pharmacy_id into v_pharmacy_id from public.jobs j
    where j.id = p_job_id;
  if not found then raise exception 'job_not_found'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  select p.* into v_pharmacy from public.pharmacies p
    where p.id = v_pharmacy_id for update;
  if not found then raise exception 'job_not_found'; end if;
  select j.* into v_job from public.jobs j where j.id = p_job_id for update;
  if not found or v_job.pharmacy_id <> v_pharmacy_id
     or v_job.owner_id <> v_uid or v_pharmacy.owner_id <> v_uid then
    raise exception 'job_not_found';
  end if;
  if not exists (select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role = 'pharmacy_owner') then
    raise exception 'wrong_role';
  end if;
  if v_job.status <> 'open' or v_job.expires_at <= now() then
    raise exception 'invalid_state';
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
  update public.jobs as j set title = v_title, description = v_description,
    target_role = v_target_role, employment_type = v_employment_type,
    area = v_area, salary_min_piasters = v_salary_min,
    salary_max_piasters = v_salary_max, salary_period = v_salary_period,
    housing_provided = v_housing, transport_allowance = v_transport
    where j.id = p_job_id;
end;
$$;
revoke all on function private.update_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean
) from public, anon, authenticated;
grant execute on function private.update_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean
) to authenticated;
create function public.update_job(
  p_job_id uuid, p_title text, p_description text, p_target_role text,
  p_employment_type text, p_area text, p_salary_min_piasters integer,
  p_salary_max_piasters integer, p_salary_period text,
  p_housing_provided boolean, p_transport_allowance boolean
) returns void language sql security invoker set search_path = '' as $$
  select private.update_job(p_job_id, p_title, p_description,
    p_target_role, p_employment_type, p_area, p_salary_min_piasters,
    p_salary_max_piasters, p_salary_period, p_housing_provided,
    p_transport_allowance);
$$;
revoke all on function public.update_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean
) from public, anon, authenticated;
grant execute on function public.update_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean
) to authenticated;

create function private.close_job(p_job_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid()); v_pharmacy_id uuid;
  v_pharmacy public.pharmacies%rowtype; v_job public.jobs%rowtype;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select j.pharmacy_id into v_pharmacy_id from public.jobs j
    where j.id = p_job_id;
  if not found then raise exception 'job_not_found'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  select p.* into v_pharmacy from public.pharmacies p
    where p.id = v_pharmacy_id for update;
  if not found then raise exception 'job_not_found'; end if;
  select j.* into v_job from public.jobs j where j.id = p_job_id for update;
  if not found or v_job.pharmacy_id <> v_pharmacy_id
     or v_job.owner_id <> v_uid or v_pharmacy.owner_id <> v_uid then
    raise exception 'job_not_found';
  end if;
  if not exists (select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role = 'pharmacy_owner') then
    raise exception 'wrong_role';
  end if;
  if v_job.status <> 'open' then raise exception 'invalid_state'; end if;
  update public.jobs as j set status = 'closed' where j.id = p_job_id;
end;
$$;
revoke all on function private.close_job(uuid) from public, anon, authenticated;
grant execute on function private.close_job(uuid) to authenticated;
create function public.close_job(p_job_id uuid)
returns void language sql security invoker set search_path = '' as $$
  select private.close_job(p_job_id);
$$;
revoke all on function public.close_job(uuid) from public, anon, authenticated;
grant execute on function public.close_job(uuid) to authenticated;

create function private.reopen_job(p_job_id uuid, p_duration_days integer)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid()); v_pharmacy_id uuid;
  v_pharmacy public.pharmacies%rowtype; v_job public.jobs%rowtype;
  v_duration interval;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select j.pharmacy_id into v_pharmacy_id from public.jobs j
    where j.id = p_job_id;
  if not found then raise exception 'job_not_found'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  select p.* into v_pharmacy from public.pharmacies p
    where p.id = v_pharmacy_id for update;
  if not found then raise exception 'job_not_found'; end if;
  select j.* into v_job from public.jobs j where j.id = p_job_id for update;
  if not found or v_job.pharmacy_id <> v_pharmacy_id
     or v_job.owner_id <> v_uid or v_pharmacy.owner_id <> v_uid then
    raise exception 'job_not_found';
  end if;
  if not exists (select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role = 'pharmacy_owner') then
    raise exception 'wrong_role';
  end if;
  if not (v_job.status = 'closed'
      or (v_job.status = 'open' and v_job.expires_at <= now())) then
    raise exception 'invalid_state';
  end if;
  if v_pharmacy.status <> 'verified' then
    raise exception 'pharmacy_not_verified';
  end if;
  if v_pharmacy.location is null then
    raise exception 'pharmacy_location_required';
  end if;
  v_duration := private.job_duration_interval(p_duration_days);
  if (select count(*) from public.jobs j
      where j.pharmacy_id = v_pharmacy_id and j.id <> p_job_id
        and j.status = 'open' and j.expires_at > now()) >= 20 then
    raise exception 'too_many_open_jobs';
  end if;
  update public.jobs as j set status = 'open', expires_at = now() + v_duration
    where j.id = p_job_id;
end;
$$;
revoke all on function private.reopen_job(uuid,integer)
  from public, anon, authenticated;
grant execute on function private.reopen_job(uuid,integer) to authenticated;
create function public.reopen_job(p_job_id uuid, p_duration_days integer)
returns void language sql security invoker set search_path = '' as $$
  select private.reopen_job(p_job_id, p_duration_days);
$$;
revoke all on function public.reopen_job(uuid,integer)
  from public, anon, authenticated;
grant execute on function public.reopen_job(uuid,integer) to authenticated;
