-- Step 10a: client notification RPCs and service-role delivery RPCs.

create function private.register_device_token(p_token text, p_platform text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_token text := pg_catalog.btrim(p_token);
  v_token_id uuid;
  v_existing_user_id uuid;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if p_platform is distinct from 'android' then
    raise exception 'invalid_platform';
  end if;
  if v_token is null or char_length(v_token) not between 20 and 4096
     or v_token ~ '[[:space:]]' then
    raise exception 'invalid_token';
  end if;

  select d.id,d.user_id into v_token_id,v_existing_user_id
  from public.device_tokens as d where d.token=v_token for update;

  if v_token_id is null then
    insert into public.device_tokens as d (user_id,token,platform)
    values (v_uid,v_token,p_platform)
    on conflict (token) do nothing
    returning d.id,d.user_id into v_token_id,v_existing_user_id;
    if v_token_id is null then
      select d.id,d.user_id into v_token_id,v_existing_user_id
      from public.device_tokens as d where d.token=v_token for update;
    end if;
  end if;

  if v_existing_user_id is distinct from v_uid then
    delete from public.notification_deliveries as d
    where d.device_token_id = v_token_id;
  end if;
  update public.device_tokens as d set
    user_id=v_uid,platform=p_platform,last_seen_at=now()
  where d.id=v_token_id;
end;
$$;
revoke all on function private.register_device_token(text,text)
  from public, anon;
grant execute on function private.register_device_token(text,text)
  to authenticated;

create function public.register_device_token(p_token text, p_platform text)
returns void language sql set search_path = '' as $$
  select private.register_device_token(p_token, p_platform);
$$;
revoke all on function public.register_device_token(text,text)
  from public, anon;
grant execute on function public.register_device_token(text,text)
  to authenticated;

create function private.unregister_device_token(p_token text)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  delete from public.device_tokens as d
  where d.user_id = v_uid and d.token = pg_catalog.btrim(p_token);
end;
$$;
revoke all on function private.unregister_device_token(text)
  from public, anon;
grant execute on function private.unregister_device_token(text)
  to authenticated;

create function public.unregister_device_token(p_token text)
returns void language sql set search_path = '' as $$
  select private.unregister_device_token(p_token);
$$;
revoke all on function public.unregister_device_token(text)
  from public, anon;
grant execute on function public.unregister_device_token(text)
  to authenticated;

create function private.get_my_notification_preferences()
returns table (
  push_enabled boolean,
  new_application_push boolean,
  application_status_push boolean,
  verification_push boolean
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  return query
  select coalesce(p.push_enabled, true),
    coalesce(p.new_application_push, true),
    coalesce(p.application_status_push, true),
    coalesce(p.verification_push, true)
  from (values (v_uid)) as caller(user_id)
  left join public.notification_preferences as p
    on p.user_id = caller.user_id;
end;
$$;
revoke all on function private.get_my_notification_preferences()
  from public, anon;
grant execute on function private.get_my_notification_preferences()
  to authenticated;

create function public.get_my_notification_preferences()
returns table (
  push_enabled boolean,
  new_application_push boolean,
  application_status_push boolean,
  verification_push boolean
) language sql stable set search_path = '' as $$
  select p.push_enabled, p.new_application_push,
    p.application_status_push, p.verification_push
  from private.get_my_notification_preferences() as p;
$$;
revoke all on function public.get_my_notification_preferences()
  from public, anon;
grant execute on function public.get_my_notification_preferences()
  to authenticated;

create function private.update_my_notification_preferences(
  p_push_enabled boolean,
  p_new_application_push boolean,
  p_application_status_push boolean,
  p_verification_push boolean
) returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if p_push_enabled is null or p_new_application_push is null
     or p_application_status_push is null or p_verification_push is null then
    raise exception 'invalid_preferences';
  end if;

  insert into public.notification_preferences as p (
    user_id, push_enabled, new_application_push,
    application_status_push, verification_push
  ) values (
    v_uid, p_push_enabled, p_new_application_push,
    p_application_status_push, p_verification_push
  ) on conflict (user_id) do update set
    push_enabled = excluded.push_enabled,
    new_application_push = excluded.new_application_push,
    application_status_push = excluded.application_status_push,
    verification_push = excluded.verification_push;
end;
$$;
revoke all on function private.update_my_notification_preferences(boolean,boolean,boolean,boolean)
  from public, anon;
grant execute on function private.update_my_notification_preferences(boolean,boolean,boolean,boolean)
  to authenticated;

create function public.update_my_notification_preferences(
  p_push_enabled boolean,
  p_new_application_push boolean,
  p_application_status_push boolean,
  p_verification_push boolean
) returns void language sql set search_path = '' as $$
  select private.update_my_notification_preferences(
    p_push_enabled, p_new_application_push,
    p_application_status_push, p_verification_push
  );
$$;
revoke all on function public.update_my_notification_preferences(boolean,boolean,boolean,boolean)
  from public, anon;
grant execute on function public.update_my_notification_preferences(boolean,boolean,boolean,boolean)
  to authenticated;

