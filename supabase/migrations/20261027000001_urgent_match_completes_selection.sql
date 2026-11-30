-- A matched request has fulfilled its recruiting purpose: allow the pharmacy
-- to create another request and prevent cancelling the established match.
create or replace function private.get_my_urgent_entitlements(p_pharmacy_id uuid default null)
returns table (
  plan_code text,plan_name_ar text,plan_name_en text,included_remaining integer,
  next_price_piasters integer,subscription_ends_at timestamptz,
  can_request boolean,reason text,contact_phone_required boolean
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid()); v_ok boolean:=true; v_reason text;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.profiles p where p.id=v_uid) then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles r where r.user_id=v_uid and r.role='pharmacy_owner') then
    raise exception 'wrong_role';
  end if;
  if p_pharmacy_id is not null then
    if not exists(select 1 from public.pharmacies p where p.id=p_pharmacy_id and p.owner_id=v_uid) then
      v_ok:=false; v_reason:='pharmacy_not_found';
    elsif not exists(select 1 from public.pharmacies p where p.id=p_pharmacy_id and p.status='verified') then
      v_ok:=false; v_reason:='pharmacy_not_verified';
    elsif not exists(select 1 from public.pharmacies p where p.id=p_pharmacy_id and p.location is not null) then
      v_ok:=false; v_reason:='pharmacy_location_required';
    elsif exists(select 1 from public.urgent_requests u where u.pharmacy_id=p_pharmacy_id
      and u.status in ('awaiting_payment','live')) then
      v_ok:=false; v_reason:='active_request_exists';
    end if;
  end if;
  return query
  with active as (
    select s.*,pl.code,pl.name_ar,pl.name_en,pl.urgent_extra_price_piasters
    from public.subscriptions s join public.plans pl on pl.id=s.plan_id
    where s.user_id=v_uid and s.status='active' and s.starts_at<=now() and now()<s.ends_at
      and pl.audience='owner' order by s.ends_at,s.id limit 1
  ), trial_usage as (
    select count(*)::integer used
    from public.urgent_requests u
    where u.owner_id=v_uid and u.price_piasters=0
      and u.credit_subscription_id is null and u.status<>'cancelled'
  ), allowance as (
    select case when a.id is not null then greatest(a.urgent_limit-a.urgent_used,0)
      else greatest(private.urgent_free_attempt_limit()-t.used,0) end remaining
    from trial_usage t left join active a on true
  )
  select coalesce(a.code,'owner_pay_per_request'),
    coalesce(a.name_ar,b.name_ar),coalesce(a.name_en,b.name_en),
    x.remaining,
    case when x.remaining>0 then 0
      else coalesce(a.urgent_extra_price_piasters,b.urgent_extra_price_piasters,k.baseline_price_piasters) end,
    a.ends_at,v_ok,v_reason,not exists(
      select 1 from auth.users auth_user
      where auth_user.id=v_uid and nullif(pg_catalog.btrim(auth_user.phone),'') is not null
    )
  from public.plans b cross join private.urgent_constants() k
    cross join allowance x left join active a on true
  where b.code='owner_pay_per_request';
end; $$;

revoke all on function private.get_my_urgent_entitlements(uuid) from public,anon;
grant execute on function private.get_my_urgent_entitlements(uuid) to authenticated;

create or replace function private.create_urgent_request(
  p_pharmacy_id uuid,p_area text,p_starts_at timestamptz,p_duration_hours integer,
  p_fee_piasters integer,p_contact_phone text default null
) returns table(request_id uuid,status text,payment_status text,payment_reference text,price_piasters integer)
language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_pharmacy public.pharmacies%rowtype;
  v_area text:=pg_catalog.btrim(p_area); v_phone text; v_auth_phone text;
  v_sub public.subscriptions%rowtype; v_constants record; v_price integer; v_id uuid; v_ref text;
  v_free_attempts_used integer; v_uses_free_attempt boolean:=false;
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
  if p_duration_hours not in (2,4,8) then raise exception 'invalid_duration'; end if;
  if p_fee_piasters is null or p_fee_piasters not between 10000 and 500000 then raise exception 'invalid_fee'; end if;
  if exists(select 1 from public.urgent_requests u where u.pharmacy_id=p_pharmacy_id and u.status in ('awaiting_payment','live')) then raise exception 'active_request_exists'; end if;
  if (select count(*) from public.urgent_requests u where u.owner_id=v_uid and u.created_at>now()-interval '24 hours')>=v_constants.max_owner_daily then raise exception 'too_many_requests_today'; end if;
  select u.phone into v_auth_phone from auth.users u where u.id=v_uid;
  v_phone:=private.normalize_egyptian_phone(coalesce(nullif(pg_catalog.btrim(v_auth_phone),''),p_contact_phone));
  if coalesce(nullif(pg_catalog.btrim(v_auth_phone),''),p_contact_phone) is null then raise exception 'contact_phone_required'; end if;
  if v_phone is null then raise exception 'invalid_phone'; end if;
  select s.* into v_sub from public.subscriptions s join public.plans pl on pl.id=s.plan_id
  where s.user_id=v_uid and s.status='active' and s.starts_at<=now() and now()<s.ends_at
    and s.urgent_used<s.urgent_limit and pl.audience='owner'
    order by s.ends_at,s.id limit 1 for update of s;
  if found then
    v_price:=0;
  else
    select count(*)::integer into v_free_attempts_used
    from public.urgent_requests u
    where u.owner_id=v_uid and u.price_piasters=0
      and u.credit_subscription_id is null and u.status<>'cancelled';
    if v_free_attempts_used<private.urgent_free_attempt_limit() then
      v_price:=0;
      v_uses_free_attempt:=true;
    else
      select pl.urgent_extra_price_piasters into v_price from public.subscriptions s
      join public.plans pl on pl.id=s.plan_id where s.user_id=v_uid and s.status='active'
        and s.starts_at<=now() and now()<s.ends_at and pl.audience='owner'
      order by pl.urgent_extra_price_piasters,s.ends_at limit 1;
      v_price:=coalesce(v_price,v_constants.baseline_price_piasters);
    end if;
  end if;
  if v_price=0 and not v_uses_free_attempt then
    update public.subscriptions s set urgent_used=s.urgent_used+1 where s.id=v_sub.id;
  elsif v_price>0 then
    v_ref:='URG-'||upper(substr(replace(extensions.gen_random_uuid()::text,'-',''),1,8));
  end if;
  insert into public.urgent_requests(pharmacy_id,owner_id,governorate_id,area,starts_at,
    duration_hours,fee_piasters,status,payment_method,price_piasters,payment_status,
    payment_reference,credit_subscription_id,owner_contact_phone)
  values(p_pharmacy_id,v_uid,v_pharmacy.governorate_id,v_area,p_starts_at,p_duration_hours,
    p_fee_piasters,'awaiting_payment',case when v_price=0 then 'credit' else 'manual' end,v_price,
    case when v_price=0 then 'not_required' else 'awaiting' end,v_ref,
    case when v_price=0 and not v_uses_free_attempt then v_sub.id else null end,v_phone)
  returning id into v_id;
  if v_price=0 then perform private.make_urgent_request_live(v_id); end if;
  return query select u.id,u.status,u.payment_status,u.payment_reference,u.price_piasters
    from public.urgent_requests u where u.id=v_id;
end; $$;

revoke all on function private.create_urgent_request(uuid,text,timestamptz,integer,integer,text) from public,anon;
grant execute on function private.create_urgent_request(uuid,text,timestamptz,integer,integer,text) to authenticated;

create or replace function private.owner_get_urgent_response_contact(p_response_id uuid)
returns text language plpgsql stable security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_phone text;
begin
  select r.responder_snapshot->>'contact_phone' into v_phone
  from public.urgent_responses r join public.urgent_requests u on u.id=r.request_id
  where r.id=p_response_id and r.status='chosen' and u.owner_id=v_uid
    and u.status in ('matched','completed') and u.matched_response_id=r.id;
  if v_phone is null then raise exception 'response_not_found'; end if;
  return v_phone;
end; $$;

revoke all on function private.owner_get_urgent_response_contact(uuid) from public,anon;
grant execute on function private.owner_get_urgent_response_contact(uuid) to authenticated;

create or replace function private.cancel_urgent_request(p_request_id uuid) returns void
language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_req public.urgent_requests%rowtype; v_has_response boolean;
begin
  select u.* into v_req from public.urgent_requests u where u.id=p_request_id for update;
  if not found or v_req.owner_id<>v_uid then raise exception 'request_not_found'; end if;
  if v_req.status not in ('awaiting_payment','live') then raise exception 'invalid_state'; end if;
  select exists(select 1 from public.urgent_responses r where r.request_id=p_request_id and r.status<>'withdrawn') into v_has_response;
  if not v_has_response then
    if v_req.credit_subscription_id is not null then update public.subscriptions s set urgent_used=greatest(s.urgent_used-1,0) where s.id=v_req.credit_subscription_id;
    elsif v_req.payment_status='paid' then update public.urgent_requests u set payment_status='refund_due' where u.id=p_request_id; end if;
  end if;
  update public.urgent_requests u set status='cancelled' where u.id=p_request_id;
  insert into public.urgent_audit(request_id,actor_id,action) values(p_request_id,v_uid,'cancelled');
end; $$;

revoke all on function private.cancel_urgent_request(uuid) from public,anon;
grant execute on function private.cancel_urgent_request(uuid) to authenticated;
