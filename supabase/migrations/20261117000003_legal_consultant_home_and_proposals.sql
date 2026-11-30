-- Expose the configured free quota so the consultant dashboard can render an accurate balance.
drop function public.get_my_consultant_entitlements();
create function public.get_my_consultant_entitlements()
returns table(
  can_propose boolean,
  verification_state text,
  free_limit integer,
  free_remaining integer,
  free_resets_at timestamptz,
  subscription_remaining bigint
) language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_constants record;
  v_first timestamptz;
  v_used integer;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.profiles p where p.id = v_uid) then
    raise exception 'profile_missing';
  end if;
  if not exists(
    select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role = 'legal_consultant'
  ) then raise exception 'wrong_role'; end if;
  select * into v_constants from private.consultant_proposal_constants();
  select count(*)::integer, min(p.created_at)
  into v_used, v_first
  from public.legal_proposals p
  where p.consultant_id = v_uid
    and p.quota_source = 'free'
    and p.created_at > now() - v_constants.free_window;
  return query
  select
    private.has_current_consultant_credential(v_uid),
    case
      when not exists(
        select 1 from public.consultant_credentials c where c.user_id = v_uid
      ) then 'unverified'
      when exists(
        select 1 from public.consultant_credentials c
        where c.user_id = v_uid
          and c.expires_on < (now() at time zone 'Africa/Cairo')::date
      ) then 'expired'
      else 'verified'
    end,
    v_constants.free_limit,
    greatest(0, v_constants.free_limit - v_used),
    case
      when v_used >= v_constants.free_limit
      then v_first + v_constants.free_window
      else null
    end,
    coalesce(
      (
        select sum(s.proposals_limit - s.proposals_used)
        from public.subscriptions s
        join public.plans pl on pl.id = s.plan_id
        where s.user_id = v_uid
          and s.status = 'active'
          and s.starts_at <= now()
          and now() < s.ends_at
          and pl.audience = 'consultant'
      ),
      0
    )::bigint;
end;
$$;
revoke all on function public.get_my_consultant_entitlements()
  from public, anon, authenticated;
grant execute on function public.get_my_consultant_entitlements()
  to authenticated;

-- Keep consultant-facing request summaries useful without exposing owner contact data.
drop function public.list_legal_requests(text, smallint, text, integer, timestamptz, uuid);
create function public.list_legal_requests(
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
    case when v_verified then r.description else null end,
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
      or (
        v_verified
        and pg_catalog.strpos(pg_catalog.lower(r.description), pg_catalog.lower(v_query)) > 0
      )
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

drop function public.get_legal_request(uuid);
create function public.get_legal_request(p_request_id uuid)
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
    case when v_verified then r.description else null end,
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

alter table public.legal_proposals
  drop constraint if exists legal_proposals_message_check;
alter table public.legal_proposals
  add constraint legal_proposals_message_check
  check (char_length(message) between 1 and 1000);
alter table public.legal_proposals
  drop constraint if exists legal_proposals_status_check;
alter table public.legal_proposals
  add constraint legal_proposals_status_check
  check (status in ('submitted', 'shortlisted', 'withdrawn', 'chosen', 'rejected', 'declined'));

create or replace function private.validate_legal_text(
  p_value text,
  p_min integer,
  p_max integer,
  p_error text
) returns text language plpgsql immutable set search_path = '' as $$
declare
  v_value text;
  v_max integer := case when p_error = 'invalid_proposal' then 1000 else p_max end;
begin
  if p_value is null or p_value ~ '[[:cntrl:]]' then
    raise exception '%', p_error;
  end if;
  v_value := private.clean_text(p_value);
  if char_length(v_value) not between p_min and v_max then
    raise exception '%', p_error;
  end if;
  if p_error = 'invalid_proposal'
     and v_value !~ '^[[:alnum:][:space:][:punct:]]+$' then
    raise exception '%', p_error;
  end if;
  if private.job_contains_contact_info(v_value) then
    raise exception 'contact_info_not_allowed';
  end if;
  return v_value;
end;
$$;
revoke all on function private.validate_legal_text(text, integer, integer, text)
  from public, anon, authenticated, service_role;

create function public.shortlist_legal_proposal(p_proposal_id uuid)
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
    where ur.user_id = v_uid and ur.role = 'pharmacy_owner'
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
end;
$$;
revoke all on function public.shortlist_legal_proposal(uuid)
  from public, anon, authenticated;
grant execute on function public.shortlist_legal_proposal(uuid) to authenticated;

create or replace function public.choose_legal_proposal(p_proposal_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_request_id uuid;
  v_request public.legal_requests%rowtype;
  v_row record;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(
    select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role = 'pharmacy_owner'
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
  perform 1 from public.legal_proposals p
  where p.id = p_proposal_id and p.request_id = v_request_id
    and p.status in ('submitted', 'shortlisted')
  for update;
  if not found then raise exception 'invalid_proposal'; end if;
  update public.legal_proposals p
  set status = case when p.id = p_proposal_id then 'chosen' else 'rejected' end
  where p.request_id = v_request_id and p.status in ('submitted', 'shortlisted');
  update public.legal_requests r
  set status = 'matched', matched_proposal_id = p_proposal_id, matched_at = now()
  where r.id = v_request_id;
  insert into public.legal_request_audit(request_id, actor_id, action, data)
  values(
    v_request_id,
    v_uid,
    'matched',
    jsonb_build_object('proposal_id', p_proposal_id)
  );
  for v_row in
    select p.id, p.consultant_id, p.status
    from public.legal_proposals p
    where p.request_id = v_request_id and p.status in ('chosen', 'rejected')
  loop
    perform private.enqueue_notification(
      v_row.consultant_id,
      case when v_row.status = 'chosen'
        then 'legal_proposal_chosen' else 'legal_proposal_not_chosen' end,
      v_request_id,
      'legal-proposal:' || v_row.id::text || ':' ||
        case when v_row.status = 'chosen' then 'chosen' else 'not-chosen' end,
      jsonb_build_object('request_id', v_request_id::text)
    );
  end loop;
end;
$$;
revoke all on function public.choose_legal_proposal(uuid)
  from public, anon, authenticated;
grant execute on function public.choose_legal_proposal(uuid) to authenticated;
