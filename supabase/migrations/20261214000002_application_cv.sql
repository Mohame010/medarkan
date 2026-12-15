alter table public.applications add column cv_url text
  check (cv_url is null or (
    char_length(cv_url) <= 300 and
    cv_url ~ '^https://drive[.]google[.]com/file/d/[A-Za-z0-9_-]{10,100}/view([?]usp=sharing)?$'
  ));

create function private.apply_to_job_with_cv(
  p_job_id uuid,p_consent_share boolean,p_contact_phone text,
  p_answers jsonb,p_cv_url text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare v_id uuid; v_cv text := nullif(btrim(p_cv_url),'');
begin
  if v_cv is not null and (char_length(v_cv)>300 or
    v_cv !~ '^https://drive[.]google[.]com/file/d/[A-Za-z0-9_-]{10,100}/view([?]usp=sharing)?$')
  then raise exception 'invalid_cv_url'; end if;
  v_id := private.apply_to_job(p_job_id,p_consent_share,p_contact_phone,p_answers);
  update public.applications a set cv_url=v_cv where a.id=v_id;
  return v_id;
end; $$;
revoke all on function private.apply_to_job_with_cv(uuid,boolean,text,jsonb,text)
  from public,anon,authenticated;
grant execute on function private.apply_to_job_with_cv(uuid,boolean,text,jsonb,text)
  to authenticated;
create function public.apply_to_job_with_cv(
  p_job_id uuid,p_consent_share boolean,p_contact_phone text default null,
  p_answers jsonb default '[]'::jsonb,p_cv_url text default null) returns uuid
language sql security invoker set search_path = '' as $$
  select private.apply_to_job_with_cv(
    p_job_id,p_consent_share,p_contact_phone,p_answers,p_cv_url);
$$;
revoke all on function public.apply_to_job_with_cv(uuid,boolean,text,jsonb,text)
  from public,anon,authenticated;
grant execute on function public.apply_to_job_with_cv(uuid,boolean,text,jsonb,text)
  to authenticated;

create function private.get_owner_application_cv(p_application_id uuid)
returns text language sql stable security definer set search_path = '' as $$
  select a.cv_url from public.applications a
  where a.id=p_application_id and a.owner_id=(select auth.uid());
$$;
revoke all on function private.get_owner_application_cv(uuid)
  from public,anon,authenticated;
grant execute on function private.get_owner_application_cv(uuid) to authenticated;
create function public.get_owner_application_cv(p_application_id uuid)
returns text language sql security invoker set search_path = '' as $$
  select private.get_owner_application_cv(p_application_id);
$$;
revoke all on function public.get_owner_application_cv(uuid)
  from public,anon,authenticated;
grant execute on function public.get_owner_application_cv(uuid) to authenticated;
