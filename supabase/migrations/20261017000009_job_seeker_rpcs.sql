-- Step 8a seeker RPCs. Coordinates and ownership identifiers are never returned.

create function private.search_jobs(
  p_governorate_id smallint default null,
  p_target_role text default null,
  p_employment_type text default null,
  p_housing boolean default null,
  p_transport boolean default null,
  p_lat double precision default null,
  p_lng double precision default null,
  p_radius_km integer default null,
  p_limit integer default 20,
  p_after_created_at timestamptz default null,
  p_after_id uuid default null
) returns table (
  job_id uuid, title text, target_role text, employment_type text,
  area text, salary_min_piasters integer, salary_max_piasters integer,
  salary_period text, housing_provided boolean,
  transport_allowance boolean, governorate_id smallint,
  governorate_name_ar text, governorate_name_en text,
  pharmacy_name text, created_at timestamptz, expires_at timestamptz,
  distance_km numeric
) language plpgsql stable security definer set search_path = '' as $$
declare
  v_point extensions.geography;
  v_has_location_filter boolean;
  v_limit integer := least(50, greatest(1, coalesce(p_limit, 20)));
begin
  if (select auth.uid()) is null then raise exception 'unauthorized'; end if;
  if (p_after_created_at is null) <> (p_after_id is null) then
    raise exception 'invalid_filter';
  end if;
  if p_target_role is not null
     and p_target_role not in ('pharmacist', 'intern', 'both') then
    raise exception 'invalid_target_role';
  end if;
  if p_employment_type is not null
     and p_employment_type not in ('full_time', 'part_time', 'shift') then
    raise exception 'invalid_employment_type';
  end if;
  if p_governorate_id is not null and not exists (
    select 1 from public.governorates g
    where g.id = p_governorate_id and g.is_active
  ) then raise exception 'unknown_reference'; end if;
  v_has_location_filter := p_lat is not null
    and p_lng is not null and p_radius_km is not null;
  if not ((p_lat is null and p_lng is null and p_radius_km is null)
      or (p_lat is not null and p_lng is not null
        and p_radius_km is not null)) then
    raise exception 'invalid_filter';
  end if;
  if v_has_location_filter then
    v_point := private.make_egypt_location(p_lat, p_lng);
    if p_radius_km not between 1 and 100 then
      raise exception 'invalid_filter';
    end if;
  end if;
  return query
  select j.id, j.title, j.target_role, j.employment_type, j.area,
    j.salary_min_piasters, j.salary_max_piasters, j.salary_period,
    j.housing_provided, j.transport_allowance, j.governorate_id,
    g.name_ar, g.name_en, p.name, j.created_at, j.expires_at,
    case when v_has_location_filter then
      pg_catalog.round((extensions.st_distance(p.location, v_point)
        / 500.0)::numeric) * 0.5
    else null::numeric end
  from public.jobs j
  join public.pharmacies p on p.id = j.pharmacy_id
  join public.governorates g on g.id = j.governorate_id
  where j.status = 'open' and j.expires_at > now()
    and p.status = 'verified' and p.location is not null
    and (p_governorate_id is null or j.governorate_id = p_governorate_id)
    and (p_target_role is null or j.target_role = p_target_role
      or j.target_role = 'both')
    and (p_employment_type is null
      or j.employment_type = p_employment_type)
    and (p_housing is null or j.housing_provided = p_housing)
    and (p_transport is null or j.transport_allowance = p_transport)
    and (not v_has_location_filter or extensions.st_dwithin(
      p.location, v_point, p_radius_km * 1000.0))
    and (p_after_id is null or (j.created_at, j.id)
      < (p_after_created_at, p_after_id))
  order by j.created_at desc, j.id desc
  limit v_limit;
end;
$$;
revoke all on function private.search_jobs(
  smallint,text,text,boolean,boolean,double precision,double precision,
  integer,integer,timestamptz,uuid
) from public, anon, authenticated;
grant execute on function private.search_jobs(
  smallint,text,text,boolean,boolean,double precision,double precision,
  integer,integer,timestamptz,uuid
) to authenticated;

create function public.search_jobs(
  p_governorate_id smallint default null,
  p_target_role text default null,
  p_employment_type text default null,
  p_housing boolean default null,
  p_transport boolean default null,
  p_lat double precision default null,
  p_lng double precision default null,
  p_radius_km integer default null,
  p_limit integer default 20,
  p_after_created_at timestamptz default null,
  p_after_id uuid default null
) returns table (
  job_id uuid, title text, target_role text, employment_type text,
  area text, salary_min_piasters integer, salary_max_piasters integer,
  salary_period text, housing_provided boolean,
  transport_allowance boolean, governorate_id smallint,
  governorate_name_ar text, governorate_name_en text,
  pharmacy_name text, created_at timestamptz, expires_at timestamptz,
  distance_km numeric
) language sql stable security invoker set search_path = '' as $$
  select r.job_id, r.title, r.target_role, r.employment_type, r.area,
    r.salary_min_piasters, r.salary_max_piasters, r.salary_period,
    r.housing_provided, r.transport_allowance, r.governorate_id,
    r.governorate_name_ar, r.governorate_name_en, r.pharmacy_name,
    r.created_at, r.expires_at, r.distance_km
  from private.search_jobs(p_governorate_id, p_target_role,
    p_employment_type, p_housing, p_transport, p_lat, p_lng,
    p_radius_km, p_limit, p_after_created_at, p_after_id) as r;
$$;
revoke all on function public.search_jobs(
  smallint,text,text,boolean,boolean,double precision,double precision,
  integer,integer,timestamptz,uuid
) from public, anon, authenticated;
grant execute on function public.search_jobs(
  smallint,text,text,boolean,boolean,double precision,double precision,
  integer,integer,timestamptz,uuid
) to authenticated;

create function private.get_job_details(p_job_id uuid)
returns table (
  job_id uuid, title text, description text, target_role text,
  employment_type text, area text, salary_min_piasters integer,
  salary_max_piasters integer, salary_period text,
  housing_provided boolean, transport_allowance boolean,
  governorate_id smallint, governorate_name_ar text,
  governorate_name_en text, pharmacy_name text,
  created_at timestamptz, expires_at timestamptz, distance_km numeric
) language plpgsql stable security definer set search_path = '' as $$
begin
  if (select auth.uid()) is null then raise exception 'unauthorized'; end if;
  return query
  select j.id, j.title, j.description, j.target_role, j.employment_type,
    j.area, j.salary_min_piasters, j.salary_max_piasters, j.salary_period,
    j.housing_provided, j.transport_allowance, j.governorate_id,
    g.name_ar, g.name_en, p.name, j.created_at, j.expires_at, null::numeric
  from public.jobs j
  join public.pharmacies p on p.id = j.pharmacy_id
  join public.governorates g on g.id = j.governorate_id
  where j.id = p_job_id and j.status = 'open' and j.expires_at > now()
    and p.status = 'verified' and p.location is not null;
  if not found then raise exception 'job_not_found'; end if;
end;
$$;
revoke all on function private.get_job_details(uuid)
  from public, anon, authenticated;
grant execute on function private.get_job_details(uuid) to authenticated;

create function public.get_job_details(p_job_id uuid)
returns table (
  job_id uuid, title text, description text, target_role text,
  employment_type text, area text, salary_min_piasters integer,
  salary_max_piasters integer, salary_period text,
  housing_provided boolean, transport_allowance boolean,
  governorate_id smallint, governorate_name_ar text,
  governorate_name_en text, pharmacy_name text,
  created_at timestamptz, expires_at timestamptz, distance_km numeric
) language sql stable security invoker set search_path = '' as $$
  select r.job_id, r.title, r.description, r.target_role,
    r.employment_type, r.area, r.salary_min_piasters,
    r.salary_max_piasters, r.salary_period, r.housing_provided,
    r.transport_allowance, r.governorate_id, r.governorate_name_ar,
    r.governorate_name_en, r.pharmacy_name, r.created_at,
    r.expires_at, r.distance_km
  from private.get_job_details(p_job_id) as r;
$$;
revoke all on function public.get_job_details(uuid)
  from public, anon, authenticated;
grant execute on function public.get_job_details(uuid) to authenticated;
