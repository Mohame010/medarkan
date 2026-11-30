-- Step 9a owner application RPCs. Owners receive only consented snapshot data.

create function private.owner_list_applications(
  p_job_id uuid,
  p_status text default null,
  p_limit integer default 20,
  p_after_created_at timestamptz default null,
  p_after_id uuid default null
) returns table (
  application_id uuid,
  status text,
  created_at timestamptz,
  status_changed_at timestamptz,
  applicant_full_name text,
  applicant_kind text,
  governorate_name_ar text,
  governorate_name_en text,
  university_name_ar text,
  university_name_en text,
  graduation_year smallint,
  contact_phone text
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

  if not exists (
    select 1
    from public.jobs as j
    where j.id = p_job_id and j.owner_id = v_uid
  ) then
    raise exception 'job_not_found';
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
    a.status,
    a.created_at,
    a.status_changed_at,
    a.applicant_snapshot ->> 'full_name',
    a.applicant_snapshot ->> 'kind',
    g.name_ar,
    g.name_en,
    u.name_ar,
    u.name_en,
    (a.applicant_snapshot ->> 'graduation_year')::smallint,
    a.applicant_snapshot ->> 'contact_phone'
  from public.applications as a
  left join public.governorates as g
    on g.id = (a.applicant_snapshot ->> 'governorate_id')::smallint
  left join public.universities as u
    on u.id = (a.applicant_snapshot ->> 'university_id')::smallint
  where a.job_id = p_job_id
    and a.owner_id = v_uid
    and (p_status is null or a.status = p_status)
    and (p_after_id is null
      or (a.created_at, a.id) < (p_after_created_at, p_after_id))
  order by a.created_at desc, a.id desc
  limit v_limit;
end;
$$;

revoke all on function private.owner_list_applications(
  uuid,text,integer,timestamptz,uuid
) from public, anon, authenticated;
grant execute on function private.owner_list_applications(
  uuid,text,integer,timestamptz,uuid
) to authenticated;

create function public.owner_list_applications(
  p_job_id uuid,
  p_status text default null,
  p_limit integer default 20,
  p_after_created_at timestamptz default null,
  p_after_id uuid default null
) returns table (
  application_id uuid,
  status text,
  created_at timestamptz,
  status_changed_at timestamptz,
  applicant_full_name text,
  applicant_kind text,
  governorate_name_ar text,
  governorate_name_en text,
  university_name_ar text,
  university_name_en text,
  graduation_year smallint,
  contact_phone text
)
language sql
stable
security invoker
set search_path = ''
as $$
  select a.application_id, a.status, a.created_at, a.status_changed_at,
    a.applicant_full_name, a.applicant_kind, a.governorate_name_ar,
    a.governorate_name_en, a.university_name_ar, a.university_name_en,
    a.graduation_year, a.contact_phone
  from private.owner_list_applications(
    p_job_id, p_status, p_limit, p_after_created_at, p_after_id
  ) as a;
$$;

revoke all on function public.owner_list_applications(
  uuid,text,integer,timestamptz,uuid
) from public, anon, authenticated;
grant execute on function public.owner_list_applications(
  uuid,text,integer,timestamptz,uuid
) to authenticated;

create function private.owner_set_application_status(
  p_application_id uuid,
  p_status text
) returns void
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
  if p_status is null
     or p_status not in ('shortlisted', 'rejected', 'hired') then
    raise exception 'invalid_status';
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
    and a.owner_id = v_uid
  for update;
  if not found then
    raise exception 'application_not_found';
  end if;

  if not (
    (v_application.status = 'submitted'
      and p_status in ('shortlisted', 'rejected', 'hired'))
    or (v_application.status = 'shortlisted'
      and p_status in ('rejected', 'hired'))
  ) then
    raise exception 'invalid_state';
  end if;

  update public.applications as a
  set status = p_status, status_changed_at = now()
  where a.id = v_application.id;
end;
$$;

revoke all on function private.owner_set_application_status(uuid,text)
  from public, anon, authenticated;
grant execute on function private.owner_set_application_status(uuid,text)
  to authenticated;

create function public.owner_set_application_status(
  p_application_id uuid,
  p_status text
) returns void
language sql
security invoker
set search_path = ''
as $$
  select private.owner_set_application_status(p_application_id, p_status);
$$;

revoke all on function public.owner_set_application_status(uuid,text)
  from public, anon, authenticated;
grant execute on function public.owner_set_application_status(uuid,text)
  to authenticated;
