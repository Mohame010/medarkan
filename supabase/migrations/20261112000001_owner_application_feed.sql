-- Cross-job applicant feed for pharmacy owners. Uses directional keyset
-- pagination so large histories never require OFFSET scans.

create function public.owner_list_all_applications(
  p_sort text default 'newest',
  p_limit integer default 21,
  p_after_created_at timestamptz default null,
  p_after_id uuid default null
) returns table (
  application_id uuid,
  job_id uuid,
  job_title text,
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
  contact_phone text,
  answers jsonb
)
language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_limit integer := least(51, greatest(1, coalesce(p_limit, 21)));
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if p_sort not in ('newest', 'oldest')
     or (p_after_created_at is null) <> (p_after_id is null) then
    raise exception 'invalid_filter';
  end if;

  return query
  select a.id, a.job_id, j.title, a.status, a.created_at,
    a.status_changed_at, a.applicant_snapshot ->> 'full_name',
    a.applicant_snapshot ->> 'kind', g.name_ar, g.name_en,
    u.name_ar, u.name_en,
    (a.applicant_snapshot ->> 'graduation_year')::smallint,
    a.applicant_snapshot ->> 'contact_phone',
    coalesce(a.applicant_snapshot -> 'answers', '[]'::jsonb)
  from public.applications a
  join public.jobs j on j.id = a.job_id
  left join public.governorates g
    on g.id = (a.applicant_snapshot ->> 'governorate_id')::smallint
  left join public.universities u
    on u.id = (a.applicant_snapshot ->> 'university_id')::smallint
  where a.owner_id = v_uid
    and (p_after_id is null
      or p_sort = 'newest' and (a.created_at, a.id) < (p_after_created_at, p_after_id)
      or p_sort = 'oldest' and (a.created_at, a.id) > (p_after_created_at, p_after_id))
  order by
    case when p_sort = 'newest' then a.created_at end desc,
    case when p_sort = 'newest' then a.id end desc,
    case when p_sort = 'oldest' then a.created_at end asc,
    case when p_sort = 'oldest' then a.id end asc
  limit v_limit;
end;
$$;

revoke all on function public.owner_list_all_applications(
  text,integer,timestamptz,uuid
) from public,anon,authenticated;
grant execute on function public.owner_list_all_applications(
  text,integer,timestamptz,uuid
) to authenticated;

