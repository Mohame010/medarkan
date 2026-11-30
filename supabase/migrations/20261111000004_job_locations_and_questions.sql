-- Structured public locations and optional screening questions for jobs and
-- urgent coverage. Existing rows remain readable; new client forms populate
-- the additional fields through RPCs only.

alter table public.jobs
  add column center_code text,
  add column area_code text,
  add column street_or_neighborhood text,
  add column questions jsonb not null default '[]'::jsonb;

alter table public.jobs
  add constraint jobs_center_code_check check (
    center_code is null or center_code ~ '^[a-z0-9_]{2,60}$'
  ),
  add constraint jobs_area_code_check check (
    area_code is null or area_code ~ '^[a-z0-9_]{2,60}$'
  ),
  add constraint jobs_street_check check (
    street_or_neighborhood is null
    or char_length(street_or_neighborhood) between 2 and 120
  ),
  add constraint jobs_questions_array_check check (
    jsonb_typeof(questions) = 'array'
    and jsonb_array_length(questions) <= 5
  );

grant select (center_code, area_code, street_or_neighborhood, questions)
  on public.jobs to authenticated;

alter table public.urgent_requests
  add column center_code text,
  add column area_code text;

alter table public.urgent_requests
  add constraint urgent_requests_center_code_check check (
    center_code is null or center_code ~ '^[a-z0-9_]{2,60}$'
  ),
  add constraint urgent_requests_area_code_check check (
    area_code is null or area_code ~ '^[a-z0-9_]{2,60}$'
  );

create function private.validate_job_location_questions(
  p_center_code text,
  p_area_code text,
  p_street_or_neighborhood text,
  p_questions jsonb
) returns table (
  center_code text,
  area_code text,
  street_or_neighborhood text,
  questions jsonb
)
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_street text;
  v_questions jsonb := coalesce(p_questions, '[]'::jsonb);
begin
  if p_center_code is null or p_center_code !~ '^[a-z0-9_]{2,60}$'
     or p_area_code is null or p_area_code !~ '^[a-z0-9_]{2,60}$' then
    raise exception 'invalid_location_details';
  end if;
  if p_street_or_neighborhood is null
     or p_street_or_neighborhood ~ '[[:cntrl:]]' then
    raise exception 'invalid_location_details';
  end if;
  v_street := private.clean_text(p_street_or_neighborhood);
  if char_length(v_street) not between 2 and 120
     or private.job_contains_contact_info(v_street) then
    raise exception 'invalid_location_details';
  end if;
  if jsonb_typeof(v_questions) <> 'array'
     or jsonb_array_length(v_questions) > 5
     or exists (
       select 1
       from jsonb_array_elements(v_questions) as q
       where jsonb_typeof(q) <> 'object'
          or coalesce(q ->> 'id', '') !~ '^[a-zA-Z0-9_]{2,80}$'
          or char_length(private.clean_text(coalesce(q ->> 'text', '')))
             not between 3 and 200
          or private.job_contains_contact_info(q ->> 'text')
     )
     or (select count(*) from jsonb_array_elements(v_questions)) <>
        (select count(distinct q ->> 'id') from jsonb_array_elements(v_questions) as q)
  then
    raise exception 'invalid_questions';
  end if;
  return query select p_center_code, p_area_code, v_street,
    coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', q ->> 'id',
        'text', private.clean_text(q ->> 'text')
      ) order by ordinality)
      from jsonb_array_elements(v_questions) with ordinality as x(q, ordinality)
    ), '[]'::jsonb);
end;
$$;

revoke all on function private.validate_job_location_questions(text,text,text,jsonb)
  from public, anon, authenticated;

create function private.create_job(
  p_pharmacy_id uuid, p_title text, p_description text,
  p_target_role text, p_employment_type text, p_area text,
  p_salary_min_piasters integer, p_salary_max_piasters integer,
  p_salary_period text, p_housing_provided boolean,
  p_transport_allowance boolean, p_duration_days integer,
  p_center_code text, p_area_code text, p_street_or_neighborhood text,
  p_questions jsonb
) returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_location record;
  v_job_id uuid;
begin
  select * into v_location
  from private.validate_job_location_questions(
    p_center_code, p_area_code, p_street_or_neighborhood, p_questions
  );
  v_job_id := private.create_job(
    p_pharmacy_id, p_title, p_description, p_target_role,
    p_employment_type, p_area, p_salary_min_piasters,
    p_salary_max_piasters, p_salary_period, p_housing_provided,
    p_transport_allowance, p_duration_days
  );
  update public.jobs set
    center_code = v_location.center_code,
    area_code = v_location.area_code,
    street_or_neighborhood = v_location.street_or_neighborhood,
    questions = v_location.questions
  where id = v_job_id;
  return v_job_id;
end;
$$;

revoke all on function private.create_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,integer,
  text,text,text,jsonb
) from public, anon, authenticated;
grant execute on function private.create_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,integer,
  text,text,text,jsonb
) to authenticated;

create function public.create_job(
  p_pharmacy_id uuid, p_title text, p_description text,
  p_target_role text, p_employment_type text, p_area text,
  p_salary_min_piasters integer, p_salary_max_piasters integer,
  p_salary_period text, p_housing_provided boolean,
  p_transport_allowance boolean, p_duration_days integer,
  p_center_code text, p_area_code text, p_street_or_neighborhood text,
  p_questions jsonb
) returns uuid
language sql
security invoker
set search_path = ''
as $$
  select private.create_job(
    p_pharmacy_id,p_title,p_description,p_target_role,p_employment_type,p_area,
    p_salary_min_piasters,p_salary_max_piasters,p_salary_period,
    p_housing_provided,p_transport_allowance,p_duration_days,p_center_code,
    p_area_code,p_street_or_neighborhood,p_questions
  );
$$;

revoke all on function public.create_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,integer,
  text,text,text,jsonb
) from public, anon, authenticated;
grant execute on function public.create_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,integer,
  text,text,text,jsonb
) to authenticated;

create function private.update_job(
  p_job_id uuid, p_title text, p_description text, p_target_role text,
  p_employment_type text, p_area text, p_salary_min_piasters integer,
  p_salary_max_piasters integer, p_salary_period text,
  p_housing_provided boolean, p_transport_allowance boolean,
  p_center_code text, p_area_code text, p_street_or_neighborhood text,
  p_questions jsonb
) returns void
language plpgsql
security definer
set search_path = ''
as $$
declare v_location record;
begin
  select * into v_location
  from private.validate_job_location_questions(
    p_center_code, p_area_code, p_street_or_neighborhood, p_questions
  );
  perform private.update_job(
    p_job_id,p_title,p_description,p_target_role,p_employment_type,p_area,
    p_salary_min_piasters,p_salary_max_piasters,p_salary_period,
    p_housing_provided,p_transport_allowance
  );
  update public.jobs set
    center_code = v_location.center_code,
    area_code = v_location.area_code,
    street_or_neighborhood = v_location.street_or_neighborhood,
    questions = v_location.questions
  where id = p_job_id;
end;
$$;

revoke all on function private.update_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,
  text,text,text,jsonb
) from public, anon, authenticated;
grant execute on function private.update_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,
  text,text,text,jsonb
) to authenticated;

create function public.update_job(
  p_job_id uuid, p_title text, p_description text, p_target_role text,
  p_employment_type text, p_area text, p_salary_min_piasters integer,
  p_salary_max_piasters integer, p_salary_period text,
  p_housing_provided boolean, p_transport_allowance boolean,
  p_center_code text, p_area_code text, p_street_or_neighborhood text,
  p_questions jsonb
) returns void
language sql
security invoker
set search_path = ''
as $$
  select private.update_job(
    p_job_id,p_title,p_description,p_target_role,p_employment_type,p_area,
    p_salary_min_piasters,p_salary_max_piasters,p_salary_period,
    p_housing_provided,p_transport_allowance,p_center_code,p_area_code,
    p_street_or_neighborhood,p_questions
  );
$$;

revoke all on function public.update_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,
  text,text,text,jsonb
) from public, anon, authenticated;
grant execute on function public.update_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,
  text,text,text,jsonb
) to authenticated;

drop function public.get_job_details(uuid);
drop function private.get_job_details(uuid);

create function private.get_job_details(p_job_id uuid)
returns table (
  job_id uuid, title text, description text, target_role text,
  employment_type text, area text, center_code text, area_code text,
  street_or_neighborhood text, questions jsonb,
  salary_min_piasters integer, salary_max_piasters integer,
  salary_period text, housing_provided boolean, transport_allowance boolean,
  governorate_id smallint, governorate_name_ar text,
  governorate_name_en text, pharmacy_name text,
  created_at timestamptz, expires_at timestamptz, distance_km numeric
)
language plpgsql stable security definer set search_path = ''
as $$
begin
  if (select auth.uid()) is null then raise exception 'unauthorized'; end if;
  return query
  select j.id,j.title,j.description,j.target_role,j.employment_type,j.area,
    j.center_code,j.area_code,j.street_or_neighborhood,j.questions,
    j.salary_min_piasters,j.salary_max_piasters,j.salary_period,
    j.housing_provided,j.transport_allowance,j.governorate_id,
    g.name_ar,g.name_en,p.name,j.created_at,j.expires_at,null::numeric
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
  employment_type text, area text, center_code text, area_code text,
  street_or_neighborhood text, questions jsonb,
  salary_min_piasters integer, salary_max_piasters integer,
  salary_period text, housing_provided boolean, transport_allowance boolean,
  governorate_id smallint, governorate_name_ar text,
  governorate_name_en text, pharmacy_name text,
  created_at timestamptz, expires_at timestamptz, distance_km numeric
)
language sql stable security invoker set search_path = ''
as $$ select * from private.get_job_details(p_job_id); $$;

revoke all on function public.get_job_details(uuid)
  from public, anon, authenticated;
grant execute on function public.get_job_details(uuid) to authenticated;

create function private.apply_to_job(
  p_job_id uuid, p_consent_share boolean, p_contact_phone text,
  p_answers jsonb
) returns uuid
language plpgsql security definer set search_path = ''
as $$
declare
  v_questions jsonb;
  v_answers jsonb := coalesce(p_answers, '[]'::jsonb);
  v_application_id uuid;
begin
  -- The legacy implementation acquires profile, pharmacy and job locks in the
  -- established order. Those locks remain held until this wrapper returns, so
  -- validating afterwards prevents an owner edit racing the submitted answers.
  v_application_id := private.apply_to_job(
    p_job_id, p_consent_share, p_contact_phone
  );
  select j.questions into v_questions from public.jobs j where j.id = p_job_id;
  if jsonb_typeof(v_answers) <> 'array'
     or jsonb_array_length(v_answers) <> jsonb_array_length(v_questions)
     or exists (
       select 1 from jsonb_array_elements(v_questions) q
       where not exists (
         select 1 from jsonb_array_elements(v_answers) a
         where a ->> 'question_id' = q ->> 'id'
           and a ->> 'question' = q ->> 'text'
           and coalesce(a ->> 'answer','') !~ '[[:cntrl:]]'
           and char_length(private.clean_text(coalesce(a ->> 'answer','')))
               between 1 and 500
       )
     )
  then raise exception 'answers_required'; end if;
  update public.applications set applicant_snapshot = applicant_snapshot ||
    jsonb_build_object('answers', v_answers)
  where id = v_application_id;
  return v_application_id;
end;
$$;

revoke all on function private.apply_to_job(uuid,boolean,text,jsonb)
  from public, anon, authenticated;
grant execute on function private.apply_to_job(uuid,boolean,text,jsonb)
  to authenticated;

create function public.apply_to_job(
  p_job_id uuid, p_consent_share boolean, p_contact_phone text default null,
  p_answers jsonb default '[]'::jsonb
) returns uuid
language sql security invoker set search_path = ''
as $$ select private.apply_to_job(
  p_job_id,p_consent_share,p_contact_phone,p_answers
); $$;

revoke all on function public.apply_to_job(uuid,boolean,text,jsonb)
  from public, anon, authenticated;
grant execute on function public.apply_to_job(uuid,boolean,text,jsonb)
  to authenticated;

drop function public.owner_list_applications(uuid,text,integer,timestamptz,uuid);
drop function private.owner_list_applications(uuid,text,integer,timestamptz,uuid);

create function private.owner_list_applications(
  p_job_id uuid, p_status text default null, p_limit integer default 20,
  p_after_created_at timestamptz default null, p_after_id uuid default null
) returns table (
  application_id uuid,status text,created_at timestamptz,
  status_changed_at timestamptz,applicant_full_name text,applicant_kind text,
  governorate_name_ar text,governorate_name_en text,
  university_name_ar text,university_name_en text,graduation_year smallint,
  contact_phone text,answers jsonb
)
language plpgsql stable security definer set search_path = ''
as $$
declare v_uid uuid := (select auth.uid());
  v_limit integer := least(50,greatest(1,coalesce(p_limit,20)));
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.jobs j where j.id=p_job_id and j.owner_id=v_uid)
    then raise exception 'job_not_found'; end if;
  if p_status is not null and p_status not in
    ('submitted','shortlisted','rejected','hired','withdrawn')
    then raise exception 'invalid_filter'; end if;
  if (p_after_created_at is null) <> (p_after_id is null)
    then raise exception 'invalid_filter'; end if;
  return query
  select a.id,a.status,a.created_at,a.status_changed_at,
    a.applicant_snapshot->>'full_name',a.applicant_snapshot->>'kind',
    g.name_ar,g.name_en,u.name_ar,u.name_en,
    (a.applicant_snapshot->>'graduation_year')::smallint,
    a.applicant_snapshot->>'contact_phone',
    coalesce(a.applicant_snapshot->'answers','[]'::jsonb)
  from public.applications a
  left join public.governorates g
    on g.id=(a.applicant_snapshot->>'governorate_id')::smallint
  left join public.universities u
    on u.id=(a.applicant_snapshot->>'university_id')::smallint
  where a.job_id=p_job_id and a.owner_id=v_uid
    and (p_status is null or a.status=p_status)
    and (p_after_id is null or
      (a.created_at,a.id)<(p_after_created_at,p_after_id))
  order by a.created_at desc,a.id desc limit v_limit;
end;
$$;

revoke all on function private.owner_list_applications(
  uuid,text,integer,timestamptz,uuid
) from public,anon,authenticated;
grant execute on function private.owner_list_applications(
  uuid,text,integer,timestamptz,uuid
) to authenticated;

create function public.owner_list_applications(
  p_job_id uuid,p_status text default null,p_limit integer default 20,
  p_after_created_at timestamptz default null,p_after_id uuid default null
) returns table (
  application_id uuid,status text,created_at timestamptz,
  status_changed_at timestamptz,applicant_full_name text,applicant_kind text,
  governorate_name_ar text,governorate_name_en text,
  university_name_ar text,university_name_en text,graduation_year smallint,
  contact_phone text,answers jsonb
)
language sql stable security invoker set search_path = ''
as $$ select * from private.owner_list_applications(
  p_job_id,p_status,p_limit,p_after_created_at,p_after_id
); $$;

revoke all on function public.owner_list_applications(
  uuid,text,integer,timestamptz,uuid
) from public,anon,authenticated;
grant execute on function public.owner_list_applications(
  uuid,text,integer,timestamptz,uuid
) to authenticated;

create function private.create_urgent_coverage_request(
  p_pharmacy_id uuid,p_area text,p_starts_at timestamptz,
  p_duration_hours integer,p_fee_piasters integer,p_position_type text,
  p_contact_phone text,p_center_code text,p_area_code text
) returns table(
  request_id uuid,status text,payment_status text,
  payment_reference text,price_piasters integer
)
language plpgsql security definer set search_path = ''
as $$
declare v_created record;
begin
  if p_center_code !~ '^[a-z0-9_]{2,60}$'
     or p_area_code !~ '^[a-z0-9_]{2,60}$'
    then raise exception 'invalid_location_details'; end if;
  select * into v_created from private.create_urgent_coverage_request(
    p_pharmacy_id,p_area,p_starts_at,p_duration_hours,p_fee_piasters,
    p_position_type,p_contact_phone
  );
  update public.urgent_requests set center_code=p_center_code,
    area_code=p_area_code where id=v_created.request_id;
  return query select v_created.request_id,v_created.status,
    v_created.payment_status,v_created.payment_reference,
    v_created.price_piasters;
end;
$$;

revoke all on function private.create_urgent_coverage_request(
  uuid,text,timestamptz,integer,integer,text,text,text,text
) from public,anon,authenticated;
grant execute on function private.create_urgent_coverage_request(
  uuid,text,timestamptz,integer,integer,text,text,text,text
) to authenticated;

create function public.create_urgent_coverage_request(
  p_pharmacy_id uuid,p_area text,p_starts_at timestamptz,
  p_duration_hours integer,p_fee_piasters integer,p_position_type text,
  p_contact_phone text default null,p_center_code text default null,
  p_area_code text default null
) returns table(
  request_id uuid,status text,payment_status text,
  payment_reference text,price_piasters integer
)
language sql security invoker set search_path = ''
as $$ select * from private.create_urgent_coverage_request(
  p_pharmacy_id,p_area,p_starts_at,p_duration_hours,p_fee_piasters,
  p_position_type,p_contact_phone,p_center_code,p_area_code
); $$;

revoke all on function public.create_urgent_coverage_request(
  uuid,text,timestamptz,integer,integer,text,text,text,text
) from public,anon,authenticated;
grant execute on function public.create_urgent_coverage_request(
  uuid,text,timestamptz,integer,integer,text,text,text,text
) to authenticated;

create index idx_jobs_open_governorate_keyset
  on public.jobs(governorate_id,created_at desc,id desc)
  where status='open';

-- Prevent older public RPC signatures from bypassing the new mandatory
-- structured location validation. The private legacy implementations remain
-- internal building blocks for the transactional wrappers above.
drop function public.create_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,integer
);
drop function public.update_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean
);
drop function public.apply_to_job(uuid,boolean,text);
drop function public.create_urgent_coverage_request(
  uuid,text,timestamptz,integer,integer,text,text
);

revoke all on function private.create_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,integer
) from authenticated;
revoke all on function private.update_job(
  uuid,text,text,text,text,text,integer,integer,text,boolean,boolean
) from authenticated;
revoke all on function private.apply_to_job(uuid,boolean,text)
  from authenticated;
revoke all on function private.create_urgent_coverage_request(
  uuid,text,timestamptz,integer,integer,text,text
) from authenticated;
