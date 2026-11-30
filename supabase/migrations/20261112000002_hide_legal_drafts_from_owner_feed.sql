-- Owner consultations are published requests. Draft rows are internal upload
-- state and must not appear as separate consultations in the owner feed.
create or replace function public.my_legal_requests(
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
  governorate_id smallint,
  status text,
  pharmacy_id uuid,
  target_consultant_id uuid,
  attachment_count smallint,
  published_at timestamptz,
  expires_at timestamptz,
  matched_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz
) language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists (
    select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role = 'pharmacy_owner'
  ) then raise exception 'wrong_role'; end if;
  if p_status is not null and p_status not in
    ('draft','open','matched','completed','cancelled','expired')
  then raise exception 'invalid_filter'; end if;
  if p_limit is null or p_limit not between 1 and 100
    or (p_after_created_at is null) <> (p_after_id is null)
  then raise exception 'invalid_filter'; end if;

  return query
  select
    r.id,
    r.category,
    r.urgency,
    r.title,
    r.description,
    r.governorate_id,
    r.status,
    r.pharmacy_id,
    r.target_consultant_id,
    r.attachment_count,
    r.published_at,
    r.expires_at,
    r.matched_at,
    r.completed_at,
    r.created_at
  from public.legal_requests r
  where r.owner_id = v_uid
    and (
      (p_status is null and r.status <> 'draft')
      or r.status = p_status
    )
    and (
      p_after_created_at is null
      or (r.created_at, r.id) < (p_after_created_at, p_after_id)
    )
  order by r.created_at desc, r.id desc
  limit p_limit;
end;
$$;

revoke all on function public.my_legal_requests(text,integer,timestamptz,uuid)
  from public, anon, authenticated;
grant execute on function public.my_legal_requests(text,integer,timestamptz,uuid)
  to authenticated;
