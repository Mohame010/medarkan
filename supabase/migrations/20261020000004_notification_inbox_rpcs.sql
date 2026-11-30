-- Step 10a: authenticated inbox RPCs.

create function private.list_my_notifications(
  p_limit integer default 20,
  p_after_created_at timestamptz default null,
  p_after_id uuid default null
) returns table (
  notification_id uuid,
  event_type text,
  entity_id uuid,
  data jsonb,
  read_at timestamptz,
  created_at timestamptz
) language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_limit integer := least(greatest(coalesce(p_limit,20),1),50);
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if (p_after_created_at is null) <> (p_after_id is null) then
    raise exception 'invalid_filter';
  end if;

  return query
  select n.id, n.event_type, n.entity_id, n.data, n.read_at, n.created_at
  from public.notifications as n
  where n.user_id = v_uid
    and (p_after_created_at is null
      or (n.created_at,n.id) < (p_after_created_at,p_after_id))
  order by n.created_at desc, n.id desc
  limit v_limit;
end;
$$;
revoke all on function private.list_my_notifications(integer,timestamptz,uuid)
  from public, anon;
grant execute on function private.list_my_notifications(integer,timestamptz,uuid)
  to authenticated;

create function public.list_my_notifications(
  p_limit integer default 20,
  p_after_created_at timestamptz default null,
  p_after_id uuid default null
) returns table (
  notification_id uuid,
  event_type text,
  entity_id uuid,
  data jsonb,
  read_at timestamptz,
  created_at timestamptz
) language sql stable set search_path = '' as $$
  select n.notification_id, n.event_type, n.entity_id,
    n.data, n.read_at, n.created_at
  from private.list_my_notifications(
    p_limit, p_after_created_at, p_after_id
  ) as n;
$$;
revoke all on function public.list_my_notifications(integer,timestamptz,uuid)
  from public, anon;
grant execute on function public.list_my_notifications(integer,timestamptz,uuid)
  to authenticated;

create function private.get_my_unread_notification_count()
returns integer language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_count integer;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select count(*)::integer into v_count
  from public.notifications as n
  where n.user_id = v_uid and n.read_at is null;
  return v_count;
end;
$$;
revoke all on function private.get_my_unread_notification_count()
  from public, anon;
grant execute on function private.get_my_unread_notification_count()
  to authenticated;

create function public.get_my_unread_notification_count()
returns integer language sql stable set search_path = '' as $$
  select private.get_my_unread_notification_count();
$$;
revoke all on function public.get_my_unread_notification_count()
  from public, anon;
grant execute on function public.get_my_unread_notification_count()
  to authenticated;

create function private.mark_notification_read(p_notification_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  update public.notifications as n set read_at = coalesce(n.read_at,now())
  where n.id = p_notification_id and n.user_id = v_uid;
  if not found then raise exception 'notification_not_found'; end if;
end;
$$;
revoke all on function private.mark_notification_read(uuid)
  from public, anon;
grant execute on function private.mark_notification_read(uuid)
  to authenticated;

create function public.mark_notification_read(p_notification_id uuid)
returns void language sql set search_path = '' as $$
  select private.mark_notification_read(p_notification_id);
$$;
revoke all on function public.mark_notification_read(uuid)
  from public, anon;
grant execute on function public.mark_notification_read(uuid)
  to authenticated;

create function private.mark_all_notifications_read()
returns integer language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_count integer;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  update public.notifications as n set read_at = now()
  where n.user_id = v_uid and n.read_at is null;
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;
revoke all on function private.mark_all_notifications_read()
  from public, anon;
grant execute on function private.mark_all_notifications_read()
  to authenticated;

create function public.mark_all_notifications_read()
returns integer language sql set search_path = '' as $$
  select private.mark_all_notifications_read();
$$;
revoke all on function public.mark_all_notifications_read()
  from public, anon;
grant execute on function public.mark_all_notifications_read()
  to authenticated;
