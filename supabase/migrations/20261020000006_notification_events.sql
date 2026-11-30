-- Step 10a: transactional notification creation from application and review events.

create function private.notification_daily_cap()
returns integer language sql immutable set search_path = '' as $$
  select 20;
$$;
revoke all on function private.notification_daily_cap()
  from public, anon, authenticated, service_role;

create function private.enqueue_notification(
  p_user_id uuid,
  p_event_type text,
  p_entity_id uuid,
  p_event_key text,
  p_data jsonb
) returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_notification_id uuid;
  v_push_allowed boolean;
  v_usage integer;
  v_token_id uuid;
  v_usage_date date := (now() at time zone 'Africa/Cairo')::date;
begin
  insert into public.notifications as n (
    user_id, event_type, entity_id, event_key, data
  ) values (
    p_user_id, p_event_type, p_entity_id, p_event_key, coalesce(p_data,'{}'::jsonb)
  ) on conflict (event_key) do nothing
  returning n.id into v_notification_id;

  if v_notification_id is null then return null; end if;

  select coalesce(p.push_enabled,true) and case p_event_type
    when 'new_application' then coalesce(p.new_application_push,true)
    when 'application_status_changed' then coalesce(p.application_status_push,true)
    else coalesce(p.verification_push,true)
  end into v_push_allowed
  from (values (p_user_id)) as recipient(user_id)
  left join public.notification_preferences as p
    on p.user_id = recipient.user_id;

  if not v_push_allowed or not exists (
    select 1 from public.device_tokens as t where t.user_id = p_user_id
  ) then
    return v_notification_id;
  end if;

  if p_event_type = 'new_application' then
    insert into public.notification_push_daily_usage as u (
      user_id, usage_date, push_count
    ) values (p_user_id,v_usage_date,1)
    on conflict (user_id,usage_date) do update set
      push_count = u.push_count + 1,
      updated_at = now()
    where u.push_count < private.notification_daily_cap()
    returning u.push_count into v_usage;
    if v_usage is null then return v_notification_id; end if;
  end if;

  -- The key-share lock serializes token ownership changes with delivery
  -- creation. Composite FKs also guarantee both objects have the recipient.
  for v_token_id in
    select t.id from public.device_tokens as t
    where t.user_id = p_user_id
    for key share
  loop
    insert into public.notification_deliveries (
      notification_id,device_token_id,user_id
    ) values (v_notification_id,v_token_id,p_user_id)
    on conflict (notification_id,device_token_id) do nothing;
  end loop;

  update public.notifications as n set push_enqueued = true
  where n.id = v_notification_id
    and exists (
      select 1 from public.notification_deliveries as d
      where d.notification_id = v_notification_id
    );
  return v_notification_id;
end;
$$;
revoke all on function private.enqueue_notification(uuid,text,uuid,text,jsonb)
  from public, anon, authenticated, service_role;

create function private.notify_application_inserted()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  perform private.enqueue_notification(
    new.owner_id,
    'new_application',
    new.id,
    'application:' || new.id::text || ':submitted',
    jsonb_build_object('job_id',new.job_id)
  );
  return new;
end;
$$;
revoke all on function private.notify_application_inserted()
  from public, anon, authenticated, service_role;

create trigger notify_application_inserted
  after insert on public.applications
  for each row execute function private.notify_application_inserted();

create function private.notify_application_status_changed()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if new.status is distinct from old.status
     and new.status in ('shortlisted','rejected','hired') then
    perform private.enqueue_notification(
      new.applicant_id,
      'application_status_changed',
      new.id,
      'application:' || new.id::text || ':status:' || new.status,
      jsonb_build_object('job_id',new.job_id,'status',new.status)
    );
  end if;
  return new;
end;
$$;
revoke all on function private.notify_application_status_changed()
  from public, anon, authenticated, service_role;

create trigger notify_application_status_changed
  after update of status on public.applications
  for each row execute function private.notify_application_status_changed();

create function private.notify_practitioner_verification_decided()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid;
begin
  if new.action not in ('approved','rejected','needs_resubmission') then
    return new;
  end if;
  select r.user_id into v_user_id
  from public.verification_requests as r where r.id = new.request_id;
  if v_user_id is not null then
    perform private.enqueue_notification(
      v_user_id,
      'practitioner_verification_decided',
      new.request_id,
      'practitioner-verification-audit:' || new.id::text,
      jsonb_build_object('status',new.action)
    );
  end if;
  return new;
end;
$$;
revoke all on function private.notify_practitioner_verification_decided()
  from public, anon, authenticated, service_role;

create trigger notify_practitioner_verification_decided
  after insert on public.verification_audit
  for each row execute function private.notify_practitioner_verification_decided();

create function private.notify_pharmacy_verification_decided()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  v_user_id uuid;
  v_pharmacy_id uuid;
begin
  if new.action not in ('approved','rejected','needs_resubmission') then
    return new;
  end if;
  select r.user_id, r.pharmacy_id into v_user_id, v_pharmacy_id
  from public.pharmacy_verification_requests as r
  where r.id = new.request_id;
  if v_user_id is not null then
    perform private.enqueue_notification(
      v_user_id,
      'pharmacy_verification_decided',
      new.request_id,
      'pharmacy-verification-audit:' || new.id::text,
      jsonb_build_object('pharmacy_id',v_pharmacy_id,'status',new.action)
    );
  end if;
  return new;
end;
$$;
revoke all on function private.notify_pharmacy_verification_decided()
  from public, anon, authenticated, service_role;

create trigger notify_pharmacy_verification_decided
  after insert on public.pharmacy_verification_audit
  for each row execute function private.notify_pharmacy_verification_decided();
