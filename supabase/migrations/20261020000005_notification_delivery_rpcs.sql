-- Step 10a: service-role push delivery claims and outcomes.

create function private.claim_push_deliveries(p_limit integer default 50)
returns table (
  delivery_id uuid,
  notification_id uuid,
  device_token text,
  event_type text,
  entity_id uuid,
  data jsonb,
  preferred_locale text,
  attempt integer
) language plpgsql security definer set search_path = '' as $$
declare v_limit integer := least(greatest(coalesce(p_limit,50),1),100);
begin
  update public.notification_deliveries as d set
    status = 'dead', lease_expires_at = null
  where d.status = 'processing'
    and d.lease_expires_at <= now()
    and d.attempts >= 5;

  return query
  with candidates as (
    select d.id
    from public.notification_deliveries as d
    where (
      d.status in ('pending','retry') and d.next_attempt_at <= now()
    ) or (
      d.status = 'processing' and d.lease_expires_at <= now()
    )
    order by d.next_attempt_at, d.id
    for update skip locked
    limit v_limit
  ), claimed as (
    update public.notification_deliveries as d set
      status = 'processing',
      attempts = d.attempts + 1,
      lease_expires_at = now() + interval '5 minutes'
    from candidates as c
    where d.id = c.id
    returning d.id, d.notification_id, d.device_token_id, d.attempts
  )
  select c.id, c.notification_id, t.token, n.event_type, n.entity_id,
    n.data, coalesce(p.preferred_locale,'ar'), c.attempts::integer
  from claimed as c
  join public.device_tokens as t on t.id = c.device_token_id
  join public.notifications as n on n.id = c.notification_id
  left join public.profiles as p on p.id = n.user_id
  order by c.id;
end;
$$;
revoke all on function private.claim_push_deliveries(integer)
  from public, anon, authenticated;
grant execute on function private.claim_push_deliveries(integer)
  to service_role;

create function public.claim_push_deliveries(p_limit integer default 50)
returns table (
  delivery_id uuid,
  notification_id uuid,
  device_token text,
  event_type text,
  entity_id uuid,
  data jsonb,
  preferred_locale text,
  attempt integer
) language sql set search_path = '' as $$
  select d.delivery_id, d.notification_id, d.device_token,
    d.event_type, d.entity_id, d.data, d.preferred_locale, d.attempt
  from private.claim_push_deliveries(p_limit) as d;
$$;
revoke all on function public.claim_push_deliveries(integer)
  from public, anon, authenticated;
grant execute on function public.claim_push_deliveries(integer)
  to service_role;

create function private.complete_push_delivery(
  p_delivery_id uuid,
  p_outcome text
) returns void language plpgsql security definer set search_path = '' as $$
declare
  v_device_token_id uuid;
  v_status text;
  v_attempts smallint;
begin
  if p_outcome is null
     or p_outcome not in ('sent','retry','unregistered','permanent') then
    raise exception 'invalid_outcome';
  end if;

  select d.device_token_id,d.status,d.attempts
    into v_device_token_id,v_status,v_attempts
  from public.notification_deliveries as d
  where d.id = p_delivery_id
  for update;
  if not found then raise exception 'delivery_not_found'; end if;
  if v_status <> 'processing' then raise exception 'invalid_state'; end if;

  if p_outcome = 'unregistered' then
    delete from public.device_tokens as t
    where t.id = v_device_token_id;
  elsif p_outcome = 'sent' then
    update public.notification_deliveries as d set
      status = 'sent', sent_at = now(), lease_expires_at = null
    where d.id = p_delivery_id;
  elsif p_outcome = 'permanent' or v_attempts >= 5 then
    update public.notification_deliveries as d set
      status = 'dead', lease_expires_at = null
    where d.id = p_delivery_id;
  else
    update public.notification_deliveries as d set
      status = 'retry',
      next_attempt_at = now() + pg_catalog.make_interval(
        secs => least(30 * pg_catalog.power(2,v_attempts - 1),3600)::integer
      ),
      lease_expires_at = null
    where d.id = p_delivery_id;
  end if;
end;
$$;
revoke all on function private.complete_push_delivery(uuid,text)
  from public, anon, authenticated;
grant execute on function private.complete_push_delivery(uuid,text)
  to service_role;

create function public.complete_push_delivery(
  p_delivery_id uuid,
  p_outcome text
) returns void language sql set search_path = '' as $$
  select private.complete_push_delivery(p_delivery_id,p_outcome);
$$;
revoke all on function public.complete_push_delivery(uuid,text)
  from public, anon, authenticated;
grant execute on function public.complete_push_delivery(uuid,text)
  to service_role;
