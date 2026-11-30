-- Add 12-hour urgent shifts and make urgent push fan-out durable for every
-- pharmacist account. FCM topic membership is managed by the client, while
-- this outbox remains per-device so failed sends can be retried reliably.

alter table public.urgent_requests
  drop constraint urgent_requests_duration_hours_check;
alter table public.urgent_requests
  add constraint urgent_requests_duration_hours_check
  check (duration_hours in (2,4,8,12));

create or replace function private.create_urgent_request(
  p_pharmacy_id uuid,p_area text,p_starts_at timestamptz,p_duration_hours integer,
  p_fee_piasters integer,p_contact_phone text default null
) returns table(request_id uuid,status text,payment_status text,payment_reference text,price_piasters integer)
language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_pharmacy public.pharmacies%rowtype;
  v_area text:=pg_catalog.btrim(p_area); v_phone text; v_auth_phone text;
  v_sub public.subscriptions%rowtype; v_constants record; v_price integer; v_id uuid;
  v_plan_price integer; v_free_attempts_used integer; v_daily_used integer;
  v_has_active_plan boolean:=false; v_has_credit boolean:=false;
  v_uses_free_attempt boolean:=false;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select * into v_constants from private.urgent_constants();
  v_price:=v_constants.baseline_price_piasters;
  perform 1 from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles r where r.user_id=v_uid and r.role='pharmacy_owner') then raise exception 'wrong_role'; end if;
  select p.* into v_pharmacy from public.pharmacies p where p.id=p_pharmacy_id for update;
  if not found or v_pharmacy.owner_id<>v_uid then raise exception 'pharmacy_not_found'; end if;
  if v_pharmacy.status<>'verified' then raise exception 'pharmacy_not_verified'; end if;
  if v_pharmacy.location is null then raise exception 'pharmacy_location_required'; end if;
  if v_area is null or char_length(v_area) not between 2 and 80 or v_area~'[[:cntrl:]]' then raise exception 'invalid_area'; end if;
  if p_starts_at is null or p_starts_at<now()+interval '30 minutes' or p_starts_at>now()+interval '48 hours' then raise exception 'invalid_start_time'; end if;
  if p_duration_hours not in (2,4,8,12) then raise exception 'invalid_duration'; end if;
  if p_fee_piasters is null or p_fee_piasters not between 10000 and 500000 then raise exception 'invalid_fee'; end if;
  if exists(select 1 from public.urgent_requests u where u.pharmacy_id=p_pharmacy_id and u.status in ('awaiting_payment','live')) then raise exception 'active_request_exists'; end if;
  select count(*)::integer into v_daily_used from public.urgent_requests u
    where u.owner_id=v_uid and u.created_at>now()-interval '24 hours';
  select u.phone into v_auth_phone from auth.users u where u.id=v_uid;
  v_phone:=private.normalize_egyptian_phone(coalesce(nullif(pg_catalog.btrim(v_auth_phone),''),p_contact_phone));
  if coalesce(nullif(pg_catalog.btrim(v_auth_phone),''),p_contact_phone) is null then raise exception 'contact_phone_required'; end if;
  if v_phone is null then raise exception 'invalid_phone'; end if;
  select pl.urgent_extra_price_piasters into v_plan_price
  from public.subscriptions s join public.plans pl on pl.id=s.plan_id
  where s.user_id=v_uid and s.status='active' and s.starts_at<=now() and now()<s.ends_at
    and pl.audience='owner' order by s.ends_at,s.id limit 1;
  v_has_active_plan:=found;
  if v_daily_used<v_constants.max_owner_daily and v_has_active_plan then
    select s.* into v_sub from public.subscriptions s join public.plans pl on pl.id=s.plan_id
    where s.user_id=v_uid and s.status='active' and s.starts_at<=now() and now()<s.ends_at
      and s.urgent_used<s.urgent_limit and pl.audience='owner'
      order by s.ends_at,s.id limit 1 for update of s;
    v_has_credit:=found;
  end if;
  if v_has_credit then
    v_price:=0;
  elsif v_has_active_plan then
    v_price:=coalesce(v_plan_price,v_constants.baseline_price_piasters);
  elsif v_daily_used<v_constants.max_owner_daily then
    select count(*)::integer into v_free_attempts_used
    from public.urgent_requests u
    where u.owner_id=v_uid and u.price_piasters=0
      and u.credit_subscription_id is null and u.status<>'cancelled';
    if v_free_attempts_used<private.urgent_free_attempt_limit() then
      v_price:=0;
      v_uses_free_attempt:=true;
    else
      v_price:=v_constants.baseline_price_piasters;
    end if;
  else
    v_price:=v_constants.baseline_price_piasters;
  end if;
  if v_price=0 and not v_uses_free_attempt then
    update public.subscriptions s set urgent_used=s.urgent_used+1 where s.id=v_sub.id;
  end if;
  insert into public.urgent_requests(pharmacy_id,owner_id,governorate_id,area,starts_at,
    duration_hours,fee_piasters,status,payment_method,price_piasters,payment_status,
    payment_reference,credit_subscription_id,owner_contact_phone)
  values(p_pharmacy_id,v_uid,v_pharmacy.governorate_id,v_area,p_starts_at,p_duration_hours,
    p_fee_piasters,'awaiting_payment',case when v_price=0 then 'credit' else 'online' end,v_price,
    case when v_price=0 then 'not_required' else 'awaiting' end,null,
    case when v_price=0 and not v_uses_free_attempt then v_sub.id else null end,v_phone)
  returning id into v_id;
  if v_price=0 then perform private.make_urgent_request_live(v_id); end if;
  return query select u.id,u.status,u.payment_status,u.payment_reference,u.price_piasters
    from public.urgent_requests u where u.id=v_id;
end; $$;

revoke all on function private.create_urgent_request(uuid,text,timestamptz,integer,integer,text) from public,anon;
grant execute on function private.create_urgent_request(uuid,text,timestamptz,integer,integer,text) to authenticated;

-- The urgent topic is nationwide. A caller may still pass a governorate filter,
-- but the default list and count must contain every actionable request so a
-- pharmacist opening a push notification can actually see and answer it.
create or replace function private.list_urgent_requests(
  p_governorate_id smallint default null,p_lat double precision default null,p_lng double precision default null,
  p_radius_km integer default null,p_limit integer default 20,p_after_created_at timestamptz default null,p_after_id uuid default null
) returns table(request_id uuid,pharmacy_name text,area text,governorate_id smallint,
governorate_name_ar text,governorate_name_en text,starts_at timestamptz,duration_hours smallint,
fee_piasters integer,expires_at timestamptz,response_count bigint,i_responded boolean,distance_km numeric,created_at timestamptz)
language plpgsql stable security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_gov smallint:=p_governorate_id;
  v_limit integer:=least(greatest(coalesce(p_limit,20),1),50);
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.user_roles r where r.user_id=v_uid and r.role='pharmacist') then raise exception 'wrong_role'; end if;
  if (p_after_created_at is null)<>(p_after_id is null) then raise exception 'invalid_filter'; end if;
  if (p_lat is null)<>(p_lng is null) or ((p_lat is null)<>(p_radius_km is null)) or
    (p_radius_km is not null and p_radius_km not between 1 and 100) then raise exception 'invalid_filter'; end if;
  return query select u.id,p.name,u.area,u.governorate_id,g.name_ar,g.name_en,u.starts_at,
    u.duration_hours,u.fee_piasters,u.expires_at,
    (select count(*) from public.urgent_responses r where r.request_id=u.id and r.status<>'withdrawn'),
    exists(select 1 from public.urgent_responses r where r.request_id=u.id and r.responder_id=v_uid),
    case when p_lat is null then null else round((extensions.st_distance(
      p.location,extensions.st_setsrid(extensions.st_makepoint(p_lng,p_lat),4326)::extensions.geography
    )/1000)::numeric*2)/2 end,u.created_at
  from public.urgent_requests u join public.pharmacies p on p.id=u.pharmacy_id
  join public.governorates g on g.id=u.governorate_id
  where u.status='live' and u.expires_at>now() and p.status='verified' and p.location is not null
    and (v_gov is null or u.governorate_id=v_gov)
    and (p_after_created_at is null or (u.created_at,u.id)<(p_after_created_at,p_after_id))
    and (p_radius_km is null or extensions.st_dwithin(p.location,
      extensions.st_setsrid(extensions.st_makepoint(p_lng,p_lat),4326)::extensions.geography,p_radius_km*1000))
  order by u.created_at desc,u.id desc limit v_limit;
end; $$;
revoke all on function private.list_urgent_requests(smallint,double precision,double precision,integer,integer,timestamptz,uuid) from public,anon;
grant execute on function private.list_urgent_requests(smallint,double precision,double precision,integer,integer,timestamptz,uuid) to authenticated;

create or replace function private.count_live_urgent_requests() returns bigint
language plpgsql stable security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_count bigint;
begin
 if v_uid is null then raise exception 'unauthorized'; end if;
 if not exists(select 1 from public.user_roles r where r.user_id=v_uid and r.role='pharmacist') then raise exception 'wrong_role'; end if;
 select count(*) into v_count from public.urgent_requests u join public.pharmacies p on p.id=u.pharmacy_id
 where u.status='live' and u.expires_at>now() and p.status='verified';
 return v_count;
end; $$;
revoke all on function private.count_live_urgent_requests() from public,anon;
grant execute on function private.count_live_urgent_requests() to authenticated;

-- Dedicated enqueue path without the old three-push daily cap. Every eligible
-- pharmacist gets an inbox record, even when no device token currently exists.
create or replace function private.enqueue_urgent_request_notification(
  p_user_id uuid,p_request_id uuid
) returns uuid language plpgsql security definer set search_path='' as $$
declare v_notification_id uuid; v_token_id uuid; v_push_allowed boolean;
begin
  insert into public.notifications(user_id,event_type,entity_id,event_key,data)
  values(p_user_id,'urgent_request_new',p_request_id,
    'urgent:'||p_request_id::text||':new:'||p_user_id::text,
    jsonb_build_object('request_id',p_request_id::text))
  on conflict(event_key) do nothing returning id into v_notification_id;
  if v_notification_id is null then return null; end if;

  select coalesce(p.push_enabled,true) and coalesce(p.urgent_requests_push,true)
  into v_push_allowed from (values(p_user_id)) recipient(user_id)
  left join public.notification_preferences p on p.user_id=recipient.user_id;
  if not v_push_allowed then return v_notification_id; end if;

  for v_token_id in
    select t.id from public.device_tokens t where t.user_id=p_user_id for key share
  loop
    insert into public.notification_deliveries(notification_id,device_token_id,user_id)
    values(v_notification_id,v_token_id,p_user_id)
    on conflict(notification_id,device_token_id) do nothing;
  end loop;
  update public.notifications n set push_enqueued=true where n.id=v_notification_id
    and exists(select 1 from public.notification_deliveries d where d.notification_id=v_notification_id);
  return v_notification_id;
end; $$;
revoke all on function private.enqueue_urgent_request_notification(uuid,uuid)
  from public,anon,authenticated,service_role;

create or replace function private.notify_urgent_request_status()
returns trigger language plpgsql security definer set search_path='' as $$
declare v_recipient uuid;
begin
 if new.status='live' and old.status='awaiting_payment' then
   for v_recipient in
     select distinct r.user_id from public.user_roles r
     where r.role='pharmacist' and r.user_id<>new.owner_id
   loop
     perform private.enqueue_urgent_request_notification(v_recipient,new.id);
   end loop;
   if new.payment_status='paid' then
     perform private.enqueue_notification(new.owner_id,'urgent_payment_confirmed',new.id,
       'urgent:'||new.id::text||':payment-confirmed',jsonb_build_object('request_id',new.id::text));
   end if;
 elsif new.status='cancelled' and old.status='matched' then
   select r.responder_id into v_recipient from public.urgent_responses r where r.id=old.matched_response_id;
   if v_recipient is not null then perform private.enqueue_notification(v_recipient,'urgent_request_cancelled',new.id,
     'urgent:'||new.id::text||':cancelled',jsonb_build_object('request_id',new.id::text)); end if;
 elsif new.status='expired' and old.status='live' then
   perform private.enqueue_notification(new.owner_id,'urgent_request_expired',new.id,
     'urgent:'||new.id::text||':expired',jsonb_build_object('request_id',new.id::text));
 end if;
 return new;
end; $$;
revoke all on function private.notify_urgent_request_status()
  from public,anon,authenticated,service_role;

-- When a pharmacist registers a token later, attach it to still-actionable
-- urgent notifications that were stored while the device was unreachable.
create or replace function private.register_device_token(p_token text,p_platform text)
returns void language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_token text:=pg_catalog.btrim(p_token);
  v_token_id uuid; v_existing_user_id uuid;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if p_platform is distinct from 'android' then raise exception 'invalid_platform'; end if;
  if v_token is null or char_length(v_token) not between 20 and 4096 or v_token~'[[:space:]]' then
    raise exception 'invalid_token';
  end if;
  select d.id,d.user_id into v_token_id,v_existing_user_id
    from public.device_tokens d where d.token=v_token for update;
  if v_token_id is null then
    insert into public.device_tokens as d(user_id,token,platform)
    values(v_uid,v_token,p_platform) on conflict(token) do nothing
    returning d.id,d.user_id into v_token_id,v_existing_user_id;
    if v_token_id is null then
      select d.id,d.user_id into v_token_id,v_existing_user_id
        from public.device_tokens d where d.token=v_token for update;
    end if;
  end if;
  if v_existing_user_id is distinct from v_uid then
    delete from public.notification_deliveries d where d.device_token_id=v_token_id;
  end if;
  update public.device_tokens d set user_id=v_uid,platform=p_platform,last_seen_at=now()
    where d.id=v_token_id;

  if exists(select 1 from public.user_roles r where r.user_id=v_uid and r.role='pharmacist') then
    insert into public.notification_deliveries(notification_id,device_token_id,user_id)
    select n.id,v_token_id,v_uid from public.notifications n
    join public.urgent_requests u on u.id=n.entity_id
    left join public.notification_preferences p on p.user_id=v_uid
    where n.user_id=v_uid and n.event_type='urgent_request_new'
      and u.status='live' and u.expires_at>now() and u.matched_response_id is null
      and coalesce(p.push_enabled,true) and coalesce(p.urgent_requests_push,true)
    on conflict(notification_id,device_token_id) do nothing;
    update public.notifications n set push_enqueued=true
    where n.user_id=v_uid and n.event_type='urgent_request_new'
      and exists(select 1 from public.notification_deliveries d
        where d.notification_id=n.id and d.device_token_id=v_token_id);
  end if;
end; $$;
revoke all on function private.register_device_token(text,text) from public,anon;
grant execute on function private.register_device_token(text,text) to authenticated;

-- Stop retrying as soon as the request can no longer accept a pharmacist.
create or replace function private.claim_push_deliveries(p_limit integer default 50)
returns table(delivery_id uuid,notification_id uuid,device_token text,event_type text,
  entity_id uuid,data jsonb,preferred_locale text,attempt integer)
language plpgsql security definer set search_path='' as $$
declare v_limit integer:=least(greatest(coalesce(p_limit,50),1),100);
begin
  update public.notification_deliveries d set status='dead',lease_expires_at=null
  where (d.status in ('pending','retry') or
      (d.status='processing' and d.lease_expires_at<=now())) and exists(
    select 1 from public.notifications n join public.urgent_requests u on u.id=n.entity_id
    where n.id=d.notification_id and n.event_type='urgent_request_new'
      and not (u.status='live' and coalesce(u.expires_at>now(),false)
        and u.matched_response_id is null)
  );
  update public.notification_deliveries d set status='dead',lease_expires_at=null
  where d.status='processing' and d.lease_expires_at<=now() and d.attempts>=5;

  return query with candidates as (
    select d.id from public.notification_deliveries d
    where (d.status in ('pending','retry') and d.next_attempt_at<=now())
       or (d.status='processing' and d.lease_expires_at<=now())
    order by d.next_attempt_at,d.id for update skip locked limit v_limit
  ), claimed as (
    update public.notification_deliveries d set status='processing',attempts=d.attempts+1,
      lease_expires_at=now()+interval '5 minutes' from candidates c where d.id=c.id
    returning d.id,d.notification_id,d.device_token_id,d.attempts
  )
  select c.id,c.notification_id,t.token,n.event_type,n.entity_id,n.data,
    coalesce(p.preferred_locale,'ar'),c.attempts::integer
  from claimed c join public.device_tokens t on t.id=c.device_token_id
  join public.notifications n on n.id=c.notification_id
  left join public.profiles p on p.id=n.user_id order by c.id;
end; $$;
revoke all on function private.claim_push_deliveries(integer) from public,anon,authenticated;
grant execute on function private.claim_push_deliveries(integer) to service_role;

