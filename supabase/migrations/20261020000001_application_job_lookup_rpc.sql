create function private.my_applications_for_jobs(p_job_ids uuid[])
returns table (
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
begin
  if v_uid is null then
    raise exception 'unauthorized';
  end if;
  if p_job_ids is null
     or cardinality(p_job_ids) < 1
     or cardinality(p_job_ids) > 50 then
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
    and a.job_id = any(p_job_ids);
end;
$$;

revoke all on function private.my_applications_for_jobs(uuid[])
  from public, anon, authenticated;
grant execute on function private.my_applications_for_jobs(uuid[])
  to authenticated;

create function public.my_applications_for_jobs(p_job_ids uuid[])
returns table (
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
  from private.my_applications_for_jobs(p_job_ids) as a;
$$;

revoke all on function public.my_applications_for_jobs(uuid[])
  from public, anon, authenticated;
grant execute on function public.my_applications_for_jobs(uuid[])
  to authenticated;
