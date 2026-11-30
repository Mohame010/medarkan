-- Require an owning verified pharmacy and expose case details before verification.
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
  v_title text;
  v_description text;
  v_phone text;
  v_request_id uuid;
  v_batch uuid;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select p.* into v_profile from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(
    select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role = 'pharmacy_owner'
  ) then raise exception 'wrong_role'; end if;
  if not exists(
    select 1 from public.pharmacies p
    where p.owner_id = v_uid and p.status = 'verified'
  ) then raise exception 'no_verified_pharmacy'; end if;
  if not exists(
    select 1 from public.legal_specialties s
    where s.code = p_category and s.is_active
  ) then raise exception 'invalid_category'; end if;
  if p_urgency is null or p_urgency not in ('normal', 'urgent') then
    raise exception 'invalid_urgency';
  end if;
  v_title := private.validate_legal_text(p_title, 5, 100, 'invalid_title');
  v_description := private.validate_legal_text(p_description, 20, 2000, 'invalid_description');
  if p_pharmacy_id is null then raise exception 'pharmacy_required'; end if;
  select p.* into v_pharmacy from public.pharmacies p
  where p.id = p_pharmacy_id and p.owner_id = v_uid for update;
  if not found or v_pharmacy.status <> 'verified' then
    raise exception 'pharmacy_not_found';
  end if;
  if p_target_consultant_id is not null and not exists(
    select 1 from public.consultant_profiles cp
    where cp.user_id = p_target_consultant_id and cp.is_listed and not cp.is_suspended
      and private.has_current_consultant_credential(cp.user_id)
  ) then raise exception 'unknown_reference'; end if;
  select * into v_constants from private.legal_request_constants();
  if (select count(*) from public.legal_requests r where r.owner_id = v_uid
      and r.created_at > now() - interval '24 hours') >= v_constants.owner_daily_limit then
    raise exception 'too_many_requests_today';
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
  v_phone := private.legal_phone(v_uid, p_contact_phone);
  insert into public.legal_requests(
    owner_id, pharmacy_id, target_consultant_id, category, urgency, title,
    description, governorate_id, owner_contact_phone
  ) values(
    v_uid, p_pharmacy_id, p_target_consultant_id, p_category, p_urgency,
    v_title, v_description, v_pharmacy.governorate_id, v_phone
  )
  returning id, legal_requests.upload_batch_id into v_request_id, v_batch;
  insert into public.legal_request_audit(request_id, actor_id, action)
  values(v_request_id, v_uid, 'created');
  return query select v_request_id, v_batch;
end;
$$;
revoke all on function public.create_legal_request_draft(text, text, text, text, uuid, uuid, text)
  from public, anon, authenticated;
grant execute on function public.create_legal_request_draft(text, text, text, text, uuid, uuid, text)
  to authenticated;

create function private.require_legal_request_pharmacy()
returns trigger language plpgsql set search_path = '' as $$
begin
  if new.pharmacy_id is null then
    if old.status = 'draft' and new.status = 'open' then
      raise exception 'pharmacy_required';
    end if;
  end if;
  return new;
end;
$$;
revoke all on function private.require_legal_request_pharmacy()
  from public, anon, authenticated, service_role;
create trigger require_legal_request_pharmacy
  before update of status on public.legal_requests
  for each row execute function private.require_legal_request_pharmacy();

create or replace function public.list_legal_requests(
  p_category text default null,
  p_governorate_id smallint default null,
  p_urgency text default null,
  p_limit integer default 20,
  p_after_published_at timestamptz default null,
  p_after_id uuid default null,
  p_query text default null
) returns table(
  request_id uuid,
  category text,
  urgency text,
  governorate_id smallint,
  title text,
  description text,
  attachment_count smallint,
  is_direct boolean,
  published_at timestamptz,
  expires_at timestamptz,
  pharmacy_name text
) language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_verified boolean;
  v_query text := nullif(pg_catalog.btrim(p_query), '');
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(
    select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role = 'legal_consultant'
  ) then raise exception 'wrong_role'; end if;
  if p_category is not null and not exists(
    select 1 from public.legal_specialties s
    where s.code = p_category and s.is_active
  ) then raise exception 'invalid_filter'; end if;
  if p_governorate_id is not null and not exists(
    select 1 from public.governorates g
    where g.id = p_governorate_id and g.is_active
  ) then raise exception 'invalid_filter'; end if;
  if p_urgency is not null and p_urgency not in ('normal', 'urgent') then
    raise exception 'invalid_filter';
  end if;
  if v_query is not null and char_length(v_query) > 80 then
    raise exception 'invalid_filter';
  end if;
  if p_limit is null or p_limit not between 1 and 100
     or (p_after_published_at is null) <> (p_after_id is null) then
    raise exception 'invalid_filter';
  end if;

  v_verified := exists(
    select 1 from public.consultant_credentials c
    where c.user_id = v_uid
      and c.expires_on >= (now() at time zone 'Africa/Cairo')::date
  );
  return query
  select r.id, r.category, r.urgency, r.governorate_id, r.title,
    r.description,
    case when v_verified then r.attachment_count else null end,
    r.target_consultant_id is not null, r.published_at, r.expires_at,
    ph.name
  from public.legal_requests r
  left join public.pharmacies ph on ph.id = r.pharmacy_id
  where r.status = 'open' and r.expires_at > now()
    and (r.target_consultant_id is null or r.target_consultant_id = v_uid)
    and (p_category is null or r.category = p_category)
    and (p_governorate_id is null or r.governorate_id = p_governorate_id)
    and (p_urgency is null or r.urgency = p_urgency)
    and (
      v_query is null
      or pg_catalog.strpos(pg_catalog.lower(r.title), pg_catalog.lower(v_query)) > 0
      or pg_catalog.strpos(pg_catalog.lower(coalesce(ph.name, '')), pg_catalog.lower(v_query)) > 0
      or pg_catalog.strpos(pg_catalog.lower(r.description), pg_catalog.lower(v_query)) > 0
    )
    and (
      p_after_published_at is null
      or (r.published_at, r.id) < (p_after_published_at, p_after_id)
    )
  order by r.published_at desc, r.id desc
  limit p_limit;
end;
$$;
revoke all on function public.list_legal_requests(text, smallint, text, integer, timestamptz, uuid, text)
  from public, anon, authenticated;
grant execute on function public.list_legal_requests(text, smallint, text, integer, timestamptz, uuid, text)
  to authenticated;

create or replace function public.get_legal_request(p_request_id uuid)
returns table(
  request_id uuid,
  category text,
  urgency text,
  governorate_id smallint,
  title text,
  description text,
  attachment_count smallint,
  is_direct boolean,
  published_at timestamptz,
  expires_at timestamptz,
  status text,
  pharmacy_name text
) language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_verified boolean;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(
    select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role = 'legal_consultant'
  ) then raise exception 'wrong_role'; end if;
  v_verified := exists(
    select 1 from public.consultant_credentials c
    where c.user_id = v_uid
      and c.expires_on >= (now() at time zone 'Africa/Cairo')::date
  );
  return query
  select r.id, r.category, r.urgency, r.governorate_id, r.title,
    r.description,
    case when v_verified then r.attachment_count else null end,
    r.target_consultant_id is not null, r.published_at, r.expires_at,
    r.status, ph.name
  from public.legal_requests r
  left join public.pharmacies ph on ph.id = r.pharmacy_id
  where r.id = p_request_id
    and r.status in ('open', 'matched', 'completed')
    and (r.target_consultant_id is null or r.target_consultant_id = v_uid)
    and (
      r.status = 'open'
      or exists(
        select 1 from public.legal_proposals p
        where p.id = r.matched_proposal_id and p.consultant_id = v_uid
      )
    );
  if not found then raise exception 'request_not_found'; end if;
end;
$$;
revoke all on function public.get_legal_request(uuid) from public, anon, authenticated;
grant execute on function public.get_legal_request(uuid) to authenticated;
