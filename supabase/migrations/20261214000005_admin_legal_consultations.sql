-- Admin management for legal consultations, nullable review consultant for admin-handled requests,
-- and completion notification for rating.

-- 1) Allow legal_reviews.consultant_id to be NULL when a consultation is handled by admin.
alter table public.legal_reviews alter column consultant_id drop not null;

-- 2) Allow legal_request_completed in notifications.event_type.
alter table public.notifications drop constraint if exists notifications_event_type_check;
alter table public.notifications add constraint notifications_event_type_check check (event_type in (
  'new_application','application_status_changed',
  'practitioner_verification_decided','pharmacy_verification_decided',
  'consultant_verification_decided','urgent_request_new','urgent_payment_confirmed',
  'urgent_response_received','urgent_response_chosen','urgent_response_not_chosen',
  'urgent_request_cancelled','urgent_request_expired',
  'legal_request_new','legal_direct_inquiry','legal_proposal_received',
  'legal_proposal_chosen','legal_proposal_not_chosen','legal_request_cancelled',
  'legal_request_expired','legal_review_received','legal_request_completed',
  'career_consultation_completed'
));

-- 3) Update submit_legal_review so it works both for consultant-matched and admin-handled requests.
create or replace function public.submit_legal_review(
  p_request_id uuid,
  p_stars integer,
  p_comment text default null
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_request public.legal_requests%rowtype;
  v_consultant uuid;
  v_comment text;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(
    select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role in ('pharmacy_owner', 'pharmacist')
  ) then
    raise exception 'wrong_role';
  end if;
  if p_stars is null or p_stars not between 1 and 5 then
    raise exception 'invalid_stars';
  end if;
  if p_comment is null then
    v_comment := '';
  else
    v_comment := private.validate_legal_text(p_comment, 0, 800, 'invalid_comment');
  end if;

  select r.* into v_request
  from public.legal_requests r
  where r.id = p_request_id and r.owner_id = v_uid
  for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status <> 'completed' then raise exception 'review_not_allowed'; end if;

  if v_request.matched_proposal_id is not null then
    select p.consultant_id into v_consultant
    from public.legal_proposals p
    where p.id = v_request.matched_proposal_id;
  end if;

  insert into public.legal_reviews(request_id, consultant_id, owner_id, stars, comment)
  values (p_request_id, v_consultant, v_uid, p_stars, v_comment);

  if v_consultant is not null then
    perform private.enqueue_notification(
      v_consultant,
      'legal_review_received',
      p_request_id,
      'legal-review:' || p_request_id::text || ':received',
      jsonb_build_object('request_id', p_request_id::text)
    );
  end if;
exception when unique_violation then
  raise exception 'already_reviewed';
end;
$$;
revoke all on function public.submit_legal_review(uuid, integer, text)
  from public, anon, authenticated;
grant execute on function public.submit_legal_review(uuid, integer, text)
  to authenticated;

-- 4) Admin: list legal consultation requests with requester details, proposals count, and review.
create function private.admin_list_legal_requests(
  p_status text default null,
  p_limit integer default 20,
  p_after_created_at timestamptz default null,
  p_after_id uuid default null
) returns table(
  request_id uuid,
  category text,
  urgency text,
  title text,
  description text,
  status text,
  owner_full_name text,
  owner_contact_phone text,
  governorate_name_ar text,
  governorate_name_en text,
  pharmacy_name text,
  proposals_count bigint,
  review_stars smallint,
  review_comment text,
  review_created_at timestamptz,
  created_at timestamptz,
  matched_at timestamptz,
  completed_at timestamptz
)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not exists(select 1 from public.admin_users a where a.user_id = (select auth.uid()))
    or coalesce((select auth.jwt()->>'aal'), '') <> 'aal2'
  then
    raise exception 'forbidden';
  end if;
  if p_limit is null or p_limit not between 1 and 50
    or (p_after_created_at is null) <> (p_after_id is null)
    or (p_status is not null and p_status not in ('open', 'matched', 'completed', 'cancelled', 'expired'))
  then
    raise exception 'invalid_filter';
  end if;

  return query
  select
    r.id,
    r.category,
    r.urgency,
    r.title,
    r.description,
    r.status,
    op.full_name,
    r.owner_contact_phone,
    g.name_ar,
    g.name_en,
    ph.name,
    (select count(*) from public.legal_proposals lp where lp.request_id = r.id),
    rv.stars,
    rv.comment,
    rv.created_at,
    r.created_at,
    r.matched_at,
    r.completed_at
  from public.legal_requests r
  join public.profiles op on op.id = r.owner_id
  join public.governorates g on g.id = r.governorate_id
  left join public.pharmacies ph on ph.id = r.pharmacy_id
  left join public.legal_reviews rv on rv.request_id = r.id
  where r.status <> 'draft'
    and (p_status is null or r.status = p_status)
    and (p_after_created_at is null or (r.created_at, r.id) < (p_after_created_at, p_after_id))
  order by r.created_at desc, r.id desc
  limit p_limit;
end;
$$;
revoke all on function private.admin_list_legal_requests(text, integer, timestamptz, uuid)
  from public, anon, authenticated;
grant execute on function private.admin_list_legal_requests(text, integer, timestamptz, uuid)
  to authenticated;

create function public.admin_list_legal_requests(
  p_status text default null,
  p_limit integer default 20,
  p_after_created_at timestamptz default null,
  p_after_id uuid default null
) returns table(
  request_id uuid,
  category text,
  urgency text,
  title text,
  description text,
  status text,
  owner_full_name text,
  owner_contact_phone text,
  governorate_name_ar text,
  governorate_name_en text,
  pharmacy_name text,
  proposals_count bigint,
  review_stars smallint,
  review_comment text,
  review_created_at timestamptz,
  created_at timestamptz,
  matched_at timestamptz,
  completed_at timestamptz
)
language sql stable security invoker set search_path = '' as $$
  select * from private.admin_list_legal_requests(p_status, p_limit, p_after_created_at, p_after_id);
$$;
revoke all on function public.admin_list_legal_requests(text, integer, timestamptz, uuid)
  from public, anon, authenticated;
grant execute on function public.admin_list_legal_requests(text, integer, timestamptz, uuid)
  to authenticated;

-- 5) Admin: list proposals (applicants) for a specific legal request (admin-only visibility).
create function private.admin_list_legal_proposals(p_request_id uuid)
returns table(
  proposal_id uuid,
  status text,
  message text,
  consultant_full_name text,
  consultant_phone text,
  rate_snapshot_piasters integer,
  created_at timestamptz
)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not exists(select 1 from public.admin_users a where a.user_id = (select auth.uid()))
    or coalesce((select auth.jwt()->>'aal'), '') <> 'aal2'
  then
    raise exception 'forbidden';
  end if;
  if p_request_id is null then
    raise exception 'invalid_filter';
  end if;

  return query
  select
    lp.id,
    lp.status,
    lp.message,
    coalesce(cp.full_name, lp.consultant_snapshot->>'full_name', ''),
    lp.consultant_contact_phone,
    lp.rate_snapshot_piasters,
    lp.created_at
  from public.legal_proposals lp
  left join public.profiles cp on cp.id = lp.consultant_id
  where lp.request_id = p_request_id
  order by lp.created_at desc, lp.id desc;
end;
$$;
revoke all on function private.admin_list_legal_proposals(uuid)
  from public, anon, authenticated;
grant execute on function private.admin_list_legal_proposals(uuid)
  to authenticated;

create function public.admin_list_legal_proposals(p_request_id uuid)
returns table(
  proposal_id uuid,
  status text,
  message text,
  consultant_full_name text,
  consultant_phone text,
  rate_snapshot_piasters integer,
  created_at timestamptz
)
language sql stable security invoker set search_path = '' as $$
  select * from private.admin_list_legal_proposals(p_request_id);
$$;
revoke all on function public.admin_list_legal_proposals(uuid)
  from public, anon, authenticated;
grant execute on function public.admin_list_legal_proposals(uuid)
  to authenticated;

-- 6) Admin: accept (receive) an open legal consultation request.
create function private.admin_accept_legal_request(p_request_id uuid)
returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_status text;
begin
  if not exists(select 1 from public.admin_users a where a.user_id = v_uid)
    or coalesce((select auth.jwt()->>'aal'), '') <> 'aal2'
  then
    raise exception 'forbidden';
  end if;
  select r.status into v_status
  from public.legal_requests r
  where r.id = p_request_id
  for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_status <> 'open' then raise exception 'invalid_state'; end if;

  update public.legal_requests r
  set status = 'matched', matched_at = now()
  where r.id = p_request_id;

  insert into public.legal_request_audit(request_id, actor_id, action, data)
  values (p_request_id, v_uid, 'matched', jsonb_build_object('handled_by', 'admin'));
end;
$$;
revoke all on function private.admin_accept_legal_request(uuid)
  from public, anon, authenticated;
grant execute on function private.admin_accept_legal_request(uuid)
  to authenticated;

create function public.admin_accept_legal_request(p_request_id uuid)
returns void
language sql security invoker set search_path = '' as $$
  select private.admin_accept_legal_request(p_request_id);
$$;
revoke all on function public.admin_accept_legal_request(uuid)
  from public, anon, authenticated;
grant execute on function public.admin_accept_legal_request(uuid)
  to authenticated;

-- 7) Admin: mark an accepted legal consultation request as completed and notify requester to rate.
create function private.admin_complete_legal_request(p_request_id uuid)
returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_request public.legal_requests%rowtype;
begin
  if not exists(select 1 from public.admin_users a where a.user_id = v_uid)
    or coalesce((select auth.jwt()->>'aal'), '') <> 'aal2'
  then
    raise exception 'forbidden';
  end if;
  select r.* into v_request
  from public.legal_requests r
  where r.id = p_request_id
  for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status <> 'matched' then raise exception 'invalid_state'; end if;

  update public.legal_requests r
  set status = 'completed', completed_at = now()
  where r.id = p_request_id;

  insert into public.legal_request_audit(request_id, actor_id, action, data)
  values (p_request_id, v_uid, 'completed', jsonb_build_object('handled_by', 'admin'));

  perform private.enqueue_notification(
    v_request.owner_id,
    'legal_request_completed',
    p_request_id,
    'legal-request:' || p_request_id::text || ':completed',
    jsonb_build_object('request_id', p_request_id::text)
  );
end;
$$;
revoke all on function private.admin_complete_legal_request(uuid)
  from public, anon, authenticated;
grant execute on function private.admin_complete_legal_request(uuid)
  to authenticated;

create function public.admin_complete_legal_request(p_request_id uuid)
returns void
language sql security invoker set search_path = '' as $$
  select private.admin_complete_legal_request(p_request_id);
$$;
revoke all on function public.admin_complete_legal_request(uuid)
  from public, anon, authenticated;
grant execute on function public.admin_complete_legal_request(uuid)
  to authenticated;
