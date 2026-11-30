-- Step 13a: urgent single-day pharmacy coverage service.
-- All prices below are commercial placeholders pending owner approval.

alter table public.plans drop constraint plans_audience_check;
alter table public.plans add constraint plans_audience_check
  check (audience in ('practitioner', 'owner'));
alter table public.plans drop constraint plans_applications_included_check;
alter table public.plans add constraint plans_applications_included_check
  check (applications_included >= 0);
alter table public.plans
  add column urgent_included integer not null default 0 check (urgent_included >= 0),
  add column urgent_extra_price_piasters integer not null default 0
    check (urgent_extra_price_piasters >= 0);

insert into public.plans (
  code, audience, name_ar, name_en, applications_included, duration_days,
  price_piasters, urgent_included, urgent_extra_price_piasters, is_active
) values
  ('owner_pay_per_request','owner','الدفع لكل طلب','Pay per request',0,30,0,0,15000,true),
  ('owner_plus_month','owner','مالك بلس الشهري','Owner Plus Monthly',0,30,0,1,12000,true),
  ('owner_pro_month','owner','مالك برو الشهري','Owner Pro Monthly',0,30,0,3,10000,true)
on conflict (code) do nothing;

alter table public.subscriptions drop constraint subscriptions_applications_limit_check;
alter table public.subscriptions add constraint subscriptions_applications_limit_check
  check (applications_limit >= 0);
alter table public.subscriptions
  add column urgent_limit integer not null default 0 check (urgent_limit >= 0),
  add column urgent_used integer not null default 0,
  add constraint subscriptions_urgent_usage_check
    check (urgent_used >= 0 and urgent_used <= urgent_limit);
create index idx_subscriptions_active_urgent_capacity
  on public.subscriptions (user_id, ends_at, id)
  where status = 'active' and urgent_used < urgent_limit;

create table public.app_config (
  key text primary key,
  value_ar text not null,
  value_en text not null,
  updated_at timestamptz not null default now()
);
alter table public.app_config enable row level security;
revoke all on public.app_config from public, anon, authenticated;
grant select on public.app_config to authenticated;
create policy app_config_authenticated_read on public.app_config
  for select to authenticated using (true);
insert into public.app_config (key,value_ar,value_en) values
  ('urgent_manual_payment_instructions',
   'حوّل المبلغ عبر وسيلة الدفع اليدوية المتفق عليها، واكتب الرقم المرجعي كما هو. سيصبح الطلب مباشرًا بعد مراجعة الدفع.',
   'Transfer the amount using the agreed manual payment method and include the reference exactly. The request goes live after payment review.'),
  ('urgent_subscription_instructions',
   'لتفعيل باقة مالك تواصل مع الدعم. التفعيل يدوي في النسخة التجريبية.',
   'Contact support to activate an owner plan. Activation is manual during the pilot.')
on conflict (key) do nothing;

create table public.urgent_requests (
  id uuid primary key default extensions.gen_random_uuid(),
  pharmacy_id uuid not null references public.pharmacies(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  governorate_id smallint not null references public.governorates(id),
  area text not null check (char_length(area) between 2 and 80),
  starts_at timestamptz not null,
  duration_hours smallint not null check (duration_hours in (2,4,8)),
  fee_piasters integer not null check (fee_piasters between 10000 and 500000),
  status text not null check (status in (
    'awaiting_payment','live','matched','expired','cancelled','completed','no_show'
  )),
  expires_at timestamptz,
  live_at timestamptz,
  payment_method text not null check (payment_method in ('credit','manual')),
  price_piasters integer not null check (price_piasters >= 0),
  payment_status text not null check (payment_status in (
    'not_required','awaiting','paid','refund_due','refunded'
  )),
  payment_reference text unique,
  credit_subscription_id uuid references public.subscriptions(id),
  matched_response_id uuid,
  owner_contact_phone text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create unique index uq_urgent_requests_active_pharmacy
  on public.urgent_requests (pharmacy_id)
  where status in ('awaiting_payment','live','matched');
create index idx_urgent_requests_owner_keyset
  on public.urgent_requests (owner_id,created_at desc,id desc);
create index idx_urgent_requests_live_governorate
  on public.urgent_requests (governorate_id,created_at desc,id desc)
  where status = 'live';
create index idx_urgent_requests_expiry
  on public.urgent_requests (expires_at,id) where status = 'live';
create trigger set_urgent_requests_updated_at before update on public.urgent_requests
  for each row execute function private.set_updated_at();
alter table public.urgent_requests enable row level security;
revoke all on public.urgent_requests from public, anon, authenticated;
grant select (
  id,pharmacy_id,owner_id,governorate_id,area,starts_at,duration_hours,
  fee_piasters,status,expires_at,live_at,payment_method,price_piasters,
  payment_status,payment_reference,credit_subscription_id,matched_response_id,
  created_at,updated_at
) on public.urgent_requests to authenticated;
create policy urgent_requests_owner_select on public.urgent_requests
  for select to authenticated using (owner_id = (select auth.uid()));

create table public.urgent_responses (
  id uuid primary key default extensions.gen_random_uuid(),
  request_id uuid not null references public.urgent_requests(id) on delete cascade,
  responder_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'submitted'
    check (status in ('submitted','withdrawn','chosen','rejected')),
  eta_minutes smallint not null check (eta_minutes in (15,30,60,90,120)),
  responder_snapshot jsonb not null check (jsonb_typeof(responder_snapshot) = 'object'),
  consented_at timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint uq_urgent_responses_request_responder unique (request_id,responder_id)
);
create index idx_urgent_responses_request_keyset
  on public.urgent_responses (request_id,created_at desc,id desc);
create index idx_urgent_responses_responder_keyset
  on public.urgent_responses (responder_id,created_at desc,id desc);
create trigger set_urgent_responses_updated_at before update on public.urgent_responses
  for each row execute function private.set_updated_at();
alter table public.urgent_responses enable row level security;
revoke all on public.urgent_responses from public, anon, authenticated;
alter table public.urgent_requests add constraint urgent_requests_matched_response_fk
  foreign key (matched_response_id) references public.urgent_responses(id);

create table public.urgent_audit (
  id bigint generated always as identity primary key,
  request_id uuid not null references public.urgent_requests(id) on delete cascade,
  actor_id uuid,
  action text not null,
  data jsonb not null default '{}'::jsonb check (jsonb_typeof(data) = 'object'),
  created_at timestamptz not null default now()
);
create index idx_urgent_audit_request_created
  on public.urgent_audit (request_id,created_at desc);
alter table public.urgent_audit enable row level security;
revoke all on public.urgent_audit from public, anon, authenticated;

alter table public.profiles add column urgent_no_show_count integer not null default 0
  check (urgent_no_show_count >= 0);

create function private.urgent_constants()
returns table (
  baseline_price_piasters integer, max_owner_daily integer,
  max_responder_daily integer, live_window interval
) language sql immutable security definer set search_path = '' as $$
  select 15000, 3, 10, interval '24 hours';
$$;
revoke all on function private.urgent_constants() from public,anon,authenticated,service_role;

create or replace function private.grant_subscription(
  p_user_id uuid, p_plan_code text, p_start timestamptz default now()
) returns uuid language plpgsql security definer set search_path = '' as $$
declare v_plan public.plans%rowtype; v_id uuid; v_has_role boolean;
begin
  if p_user_id is null then raise exception 'user_not_found'; end if;
  if p_start is null then raise exception 'invalid_start'; end if;
  select p.* into v_plan from public.plans p
  where p.code=p_plan_code and p.is_active=true;
  if not found then raise exception 'plan_not_found'; end if;
  perform 1 from public.profiles p where p.id=p_user_id for update;
  if not found then raise exception 'user_not_found'; end if;
  select exists(select 1 from public.user_roles r where r.user_id=p_user_id and
    ((v_plan.audience='practitioner' and r.role in ('pharmacist','intern')) or
     (v_plan.audience='owner' and r.role='pharmacy_owner'))) into v_has_role;
  if not v_has_role then raise exception 'subscription_role_mismatch'; end if;
  insert into public.subscriptions (
    user_id,plan_id,status,applications_limit,applications_used,
    urgent_limit,urgent_used,starts_at,ends_at
  ) values (
    p_user_id,v_plan.id,'active',v_plan.applications_included,0,
    v_plan.urgent_included,0,p_start,
    p_start+pg_catalog.make_interval(days=>v_plan.duration_days)
  ) returning id into v_id;
  return v_id;
end; $$;
revoke all on function private.grant_subscription(uuid,text,timestamptz)
  from public,anon,authenticated,service_role;
grant execute on function private.grant_subscription(uuid,text,timestamptz) to service_role;

create function private.make_urgent_request_live(p_request_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare v_status text; v_start timestamptz; v_constants record;
begin
  select * into v_constants from private.urgent_constants();
  select r.status,r.starts_at into v_status,v_start from public.urgent_requests r
  where r.id=p_request_id for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_status='live' then return; end if;
  if v_status<>'awaiting_payment' then raise exception 'invalid_state'; end if;
  if v_start<=now() then raise exception 'request_expired'; end if;
  update public.urgent_requests r set status='live',live_at=now(),
    expires_at=least(now()+v_constants.live_window,r.starts_at)
  where r.id=p_request_id;
  insert into public.urgent_audit(request_id,actor_id,action)
  values(p_request_id,(select auth.uid()),'went_live');
end; $$;
revoke all on function private.make_urgent_request_live(uuid)
  from public,anon,authenticated,service_role;

create function private.get_my_urgent_entitlements(p_pharmacy_id uuid default null)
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
      and u.status in ('awaiting_payment','live','matched')) then
      v_ok:=false; v_reason:='active_request_exists';
    end if;
  end if;
  return query
  with active as (
    select s.*,pl.code,pl.name_ar,pl.name_en,pl.urgent_extra_price_piasters
    from public.subscriptions s join public.plans pl on pl.id=s.plan_id
    where s.user_id=v_uid and s.status='active' and s.starts_at<=now() and now()<s.ends_at
      and pl.audience='owner' order by s.ends_at,s.id limit 1
  )
  select coalesce(a.code,'owner_pay_per_request'),
    coalesce(a.name_ar,b.name_ar),coalesce(a.name_en,b.name_en),
    coalesce(greatest(a.urgent_limit-a.urgent_used,0),0),
    case when coalesce(a.urgent_limit-a.urgent_used,0)>0 then 0
      else coalesce(a.urgent_extra_price_piasters,b.urgent_extra_price_piasters,k.baseline_price_piasters) end,
    a.ends_at,v_ok,v_reason,not exists(
      select 1 from auth.users auth_user
      where auth_user.id=v_uid and nullif(pg_catalog.btrim(auth_user.phone),'') is not null
    )
  from public.plans b cross join private.urgent_constants() k left join active a on true
  where b.code='owner_pay_per_request';
end; $$;
revoke all on function private.get_my_urgent_entitlements(uuid) from public,anon;
grant execute on function private.get_my_urgent_entitlements(uuid) to authenticated;
create function public.get_my_urgent_entitlements(p_pharmacy_id uuid default null)
returns table (plan_code text,plan_name_ar text,plan_name_en text,included_remaining integer,
next_price_piasters integer,subscription_ends_at timestamptz,can_request boolean,reason text,
contact_phone_required boolean)
language sql stable set search_path='' as $$ select * from private.get_my_urgent_entitlements(p_pharmacy_id); $$;
revoke all on function public.get_my_urgent_entitlements(uuid) from public,anon;
grant execute on function public.get_my_urgent_entitlements(uuid) to authenticated;

create function private.get_urgent_service_overview(p_pharmacy_id uuid)
returns table (
  next_price_piasters integer,uses_credit boolean,eligible_pharmacists_count bigint,
  avg_first_response_minutes numeric,manual_payment_instructions_ar text,
  manual_payment_instructions_en text
) language plpgsql stable security definer set search_path='' as $$
declare v_ent record; v_gov smallint;
begin
  select * into v_ent from private.get_my_urgent_entitlements(p_pharmacy_id);
  if not v_ent.can_request and v_ent.reason='pharmacy_not_found' then raise exception 'pharmacy_not_found'; end if;
  select p.governorate_id into v_gov from public.pharmacies p where p.id=p_pharmacy_id;
  return query
  with first_responses as (
    select u.id,min(r.created_at) first_at,u.live_at
    from public.urgent_requests u join public.urgent_responses r on r.request_id=u.id
    where u.governorate_id=v_gov and u.live_at>now()-interval '30 days'
    group by u.id,u.live_at
  ), stats as (
    select count(*) n,avg(extract(epoch from (f.first_at-f.live_at))/60) a from first_responses f
  )
  select v_ent.next_price_piasters,v_ent.included_remaining>0,
    (select count(distinct vc.user_id) from public.verified_credentials vc
      join public.profiles pr on pr.id=vc.user_id
      join public.user_roles ur on ur.user_id=vc.user_id and ur.role='pharmacist'
      left join public.notification_preferences np on np.user_id=vc.user_id
      where vc.kind='pharmacist' and vc.expires_on>=(now() at time zone 'Africa/Cairo')::date
        and pr.governorate_id=v_gov and coalesce(np.push_enabled,true)
        and coalesce(np.urgent_requests_push,true)),
    case when s.n>=10 then round(s.a,1) else null end,
    c.value_ar,c.value_en
  from stats s join public.app_config c on c.key='urgent_manual_payment_instructions';
end; $$;
revoke all on function private.get_urgent_service_overview(uuid) from public,anon;
grant execute on function private.get_urgent_service_overview(uuid) to authenticated;
create function public.get_urgent_service_overview(p_pharmacy_id uuid)
returns table (next_price_piasters integer,uses_credit boolean,eligible_pharmacists_count bigint,
avg_first_response_minutes numeric,manual_payment_instructions_ar text,manual_payment_instructions_en text)
language sql stable set search_path='' as $$ select * from private.get_urgent_service_overview(p_pharmacy_id); $$;
revoke all on function public.get_urgent_service_overview(uuid) from public,anon;
grant execute on function public.get_urgent_service_overview(uuid) to authenticated;

create function private.create_urgent_request(
  p_pharmacy_id uuid,p_area text,p_starts_at timestamptz,p_duration_hours integer,
  p_fee_piasters integer,p_contact_phone text default null
) returns table(request_id uuid,status text,payment_status text,payment_reference text,price_piasters integer)
language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_pharmacy public.pharmacies%rowtype;
  v_area text:=pg_catalog.btrim(p_area); v_phone text; v_auth_phone text;
  v_sub public.subscriptions%rowtype; v_constants record; v_price integer; v_id uuid; v_ref text;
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
  if exists(select 1 from public.urgent_requests u where u.pharmacy_id=p_pharmacy_id and u.status in ('awaiting_payment','live','matched')) then raise exception 'active_request_exists'; end if;
  if (select count(*) from public.urgent_requests u where u.owner_id=v_uid and u.created_at>now()-interval '24 hours')>=v_constants.max_owner_daily then raise exception 'too_many_requests_today'; end if;
  select u.phone into v_auth_phone from auth.users u where u.id=v_uid;
  v_phone:=private.normalize_egyptian_phone(coalesce(nullif(pg_catalog.btrim(v_auth_phone),''),p_contact_phone));
  if coalesce(nullif(pg_catalog.btrim(v_auth_phone),''),p_contact_phone) is null then raise exception 'contact_phone_required'; end if;
  if v_phone is null then raise exception 'invalid_phone'; end if;
  select s.* into v_sub from public.subscriptions s join public.plans pl on pl.id=s.plan_id
  where s.user_id=v_uid and s.status='active' and s.starts_at<=now() and now()<s.ends_at
    and s.urgent_used<s.urgent_limit and pl.audience='owner'
    order by s.ends_at,s.id limit 1 for update of s;
  if found then v_price:=0;
  else
    select pl.urgent_extra_price_piasters into v_price from public.subscriptions s
    join public.plans pl on pl.id=s.plan_id where s.user_id=v_uid and s.status='active'
      and s.starts_at<=now() and now()<s.ends_at and pl.audience='owner'
    order by pl.urgent_extra_price_piasters,s.ends_at limit 1;
    v_price:=coalesce(v_price,v_constants.baseline_price_piasters);
  end if;
  if v_price=0 then
    update public.subscriptions s set urgent_used=s.urgent_used+1 where s.id=v_sub.id;
  else v_ref:='URG-'||upper(substr(replace(extensions.gen_random_uuid()::text,'-',''),1,8)); end if;
  insert into public.urgent_requests(pharmacy_id,owner_id,governorate_id,area,starts_at,
    duration_hours,fee_piasters,status,payment_method,price_piasters,payment_status,
    payment_reference,credit_subscription_id,owner_contact_phone)
  values(p_pharmacy_id,v_uid,v_pharmacy.governorate_id,v_area,p_starts_at,p_duration_hours,
    p_fee_piasters,case when v_price=0 then 'awaiting_payment' else 'awaiting_payment' end,
    case when v_price=0 then 'credit' else 'manual' end,v_price,
    case when v_price=0 then 'not_required' else 'awaiting' end,v_ref,
    case when v_price=0 then v_sub.id else null end,v_phone) returning id into v_id;
  if v_price=0 then perform private.make_urgent_request_live(v_id); end if;
  return query select u.id,u.status,u.payment_status,u.payment_reference,u.price_piasters
    from public.urgent_requests u where u.id=v_id;
end; $$;
revoke all on function private.create_urgent_request(uuid,text,timestamptz,integer,integer,text) from public,anon;
grant execute on function private.create_urgent_request(uuid,text,timestamptz,integer,integer,text) to authenticated;
create function public.create_urgent_request(p_pharmacy_id uuid,p_area text,p_starts_at timestamptz,
p_duration_hours integer,p_fee_piasters integer,p_contact_phone text default null)
returns table(request_id uuid,status text,payment_status text,payment_reference text,price_piasters integer)
language sql set search_path='' as $$ select * from private.create_urgent_request(p_pharmacy_id,p_area,p_starts_at,p_duration_hours,p_fee_piasters,p_contact_phone); $$;
revoke all on function public.create_urgent_request(uuid,text,timestamptz,integer,integer,text) from public,anon;
grant execute on function public.create_urgent_request(uuid,text,timestamptz,integer,integer,text) to authenticated;

create function private.list_urgent_requests(
  p_governorate_id smallint default null,p_lat double precision default null,p_lng double precision default null,
  p_radius_km integer default null,p_limit integer default 20,p_after_created_at timestamptz default null,p_after_id uuid default null
) returns table(request_id uuid,pharmacy_name text,area text,governorate_id smallint,
governorate_name_ar text,governorate_name_en text,starts_at timestamptz,duration_hours smallint,
fee_piasters integer,expires_at timestamptz,response_count bigint,i_responded boolean,distance_km numeric,created_at timestamptz)
language plpgsql stable security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_gov smallint; v_limit integer:=least(greatest(coalesce(p_limit,20),1),50);
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.user_roles r where r.user_id=v_uid and r.role='pharmacist') then raise exception 'wrong_role'; end if;
  select p.governorate_id into v_gov from public.profiles p where p.id=v_uid;
  v_gov:=coalesce(p_governorate_id,v_gov);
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
create function public.list_urgent_requests(p_governorate_id smallint default null,p_lat double precision default null,p_lng double precision default null,
p_radius_km integer default null,p_limit integer default 20,p_after_created_at timestamptz default null,p_after_id uuid default null)
returns table(request_id uuid,pharmacy_name text,area text,governorate_id smallint,governorate_name_ar text,governorate_name_en text,
starts_at timestamptz,duration_hours smallint,fee_piasters integer,expires_at timestamptz,response_count bigint,i_responded boolean,distance_km numeric,created_at timestamptz)
language sql stable set search_path='' as $$ select * from private.list_urgent_requests(p_governorate_id,p_lat,p_lng,p_radius_km,p_limit,p_after_created_at,p_after_id); $$;
revoke all on function public.list_urgent_requests(smallint,double precision,double precision,integer,integer,timestamptz,uuid) from public,anon;
grant execute on function public.list_urgent_requests(smallint,double precision,double precision,integer,integer,timestamptz,uuid) to authenticated;

create function private.count_live_urgent_requests() returns bigint
language plpgsql stable security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_gov smallint; v_count bigint;
begin
 if v_uid is null then raise exception 'unauthorized'; end if;
 if not exists(select 1 from public.user_roles r where r.user_id=v_uid and r.role='pharmacist') then raise exception 'wrong_role'; end if;
 select p.governorate_id into v_gov from public.profiles p where p.id=v_uid;
 select count(*) into v_count from public.urgent_requests u join public.pharmacies p on p.id=u.pharmacy_id
 where u.status='live' and u.expires_at>now() and u.governorate_id=v_gov and p.status='verified';
 return v_count;
end; $$;
revoke all on function private.count_live_urgent_requests() from public,anon;
grant execute on function private.count_live_urgent_requests() to authenticated;
create function public.count_live_urgent_requests() returns bigint language sql stable set search_path=''
as $$ select private.count_live_urgent_requests(); $$;
revoke all on function public.count_live_urgent_requests() from public,anon;
grant execute on function public.count_live_urgent_requests() to authenticated;

create function private.get_urgent_request(p_request_id uuid)
returns table(request_id uuid,pharmacy_name text,area text,governorate_id smallint,
governorate_name_ar text,governorate_name_en text,starts_at timestamptz,
duration_hours smallint,fee_piasters integer,expires_at timestamptz,
response_count bigint,i_responded boolean,created_at timestamptz)
language plpgsql stable security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_gov smallint; v_owner boolean;
begin
 if v_uid is null then raise exception 'unauthorized'; end if;
 select p.governorate_id into v_gov from public.profiles p where p.id=v_uid;
 select exists(select 1 from public.urgent_requests u where u.id=p_request_id and u.owner_id=v_uid) into v_owner;
 return query select u.id,p.name,u.area,u.governorate_id,g.name_ar,g.name_en,
   u.starts_at,u.duration_hours,u.fee_piasters,u.expires_at,
   (select count(*) from public.urgent_responses r where r.request_id=u.id and r.status<>'withdrawn'),
   exists(select 1 from public.urgent_responses r where r.request_id=u.id and r.responder_id=v_uid),u.created_at
 from public.urgent_requests u join public.pharmacies p on p.id=u.pharmacy_id
 join public.governorates g on g.id=u.governorate_id
 where u.id=p_request_id and (
   v_owner or (u.governorate_id=v_gov and exists(select 1 from public.user_roles ur
     where ur.user_id=v_uid and ur.role='pharmacist') and (
       (u.status='live' and u.expires_at>now()) or exists(
         select 1 from public.urgent_responses own_response
         where own_response.request_id=u.id and own_response.responder_id=v_uid
       )
   ))
 );
 if not found then raise exception 'request_not_found'; end if;
end; $$;
revoke all on function private.get_urgent_request(uuid) from public,anon;
grant execute on function private.get_urgent_request(uuid) to authenticated;
create function public.get_urgent_request(p_request_id uuid)
returns table(request_id uuid,pharmacy_name text,area text,governorate_id smallint,
governorate_name_ar text,governorate_name_en text,starts_at timestamptz,
duration_hours smallint,fee_piasters integer,expires_at timestamptz,
response_count bigint,i_responded boolean,created_at timestamptz)
language sql stable set search_path='' as $$ select * from private.get_urgent_request(p_request_id); $$;
revoke all on function public.get_urgent_request(uuid) from public,anon;
grant execute on function public.get_urgent_request(uuid) to authenticated;

create function private.respond_to_urgent_request(p_request_id uuid,p_eta_minutes integer,
p_consent_share boolean,p_contact_phone text default null) returns uuid
language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_req public.urgent_requests%rowtype; v_phone text; v_auth_phone text;
v_id uuid; v_profile public.profiles%rowtype; v_grad integer; v_constants record;
begin
 if v_uid is null then raise exception 'unauthorized'; end if;
 select * into v_constants from private.urgent_constants();
 perform 1 from public.profiles p where p.id=v_uid for update;
 if not found then raise exception 'profile_missing'; end if;
 if not exists(select 1 from public.user_roles r where r.user_id=v_uid and r.role='pharmacist') then raise exception 'wrong_role'; end if;
 if p_consent_share is distinct from true then raise exception 'consent_required'; end if;
 if p_eta_minutes not in (15,30,60,90,120) then raise exception 'invalid_eta'; end if;
 if not exists(select 1 from public.verified_credentials c where c.user_id=v_uid and c.kind='pharmacist') then raise exception 'not_verified'; end if;
 if not exists(select 1 from public.verified_credentials c where c.user_id=v_uid and c.kind='pharmacist'
   and c.expires_on>=(now() at time zone 'Africa/Cairo')::date) then raise exception 'credential_expired'; end if;
 select u.* into v_req from public.urgent_requests u where u.id=p_request_id for update;
 if not found then raise exception 'request_not_found'; end if;
 if v_req.status<>'live' then raise exception 'request_not_live'; end if;
 if v_req.expires_at<=now() then raise exception 'request_expired'; end if;
 if v_req.owner_id=v_uid then raise exception 'cannot_respond_own'; end if;
 if exists(select 1 from public.urgent_responses r where r.request_id=p_request_id and r.responder_id=v_uid) then raise exception 'already_responded'; end if;
 if (select count(*) from public.urgent_responses r where r.responder_id=v_uid and r.created_at>now()-interval '24 hours')>=v_constants.max_responder_daily then raise exception 'too_many_responses_today'; end if;
 select u.phone into v_auth_phone from auth.users u where u.id=v_uid;
 v_phone:=private.normalize_egyptian_phone(coalesce(nullif(pg_catalog.btrim(v_auth_phone),''),p_contact_phone));
 if coalesce(nullif(pg_catalog.btrim(v_auth_phone),''),p_contact_phone) is null then raise exception 'contact_phone_required'; end if;
 if v_phone is null then raise exception 'invalid_phone'; end if;
 select p.* into v_profile from public.profiles p where p.id=v_uid;
 select d.graduation_year into v_grad from public.practitioner_details d where d.user_id=v_uid;
 insert into public.urgent_responses(request_id,responder_id,eta_minutes,responder_snapshot,consented_at)
 values(p_request_id,v_uid,p_eta_minutes,jsonb_build_object('full_name',v_profile.full_name,
   'governorate_id',v_profile.governorate_id,'graduation_year',v_grad,'contact_phone',v_phone),now())
 returning id into v_id;
 return v_id;
end; $$;
revoke all on function private.respond_to_urgent_request(uuid,integer,boolean,text) from public,anon;
grant execute on function private.respond_to_urgent_request(uuid,integer,boolean,text) to authenticated;
create function public.respond_to_urgent_request(p_request_id uuid,p_eta_minutes integer,p_consent_share boolean,p_contact_phone text default null)
returns uuid language sql set search_path='' as $$ select private.respond_to_urgent_request(p_request_id,p_eta_minutes,p_consent_share,p_contact_phone); $$;
revoke all on function public.respond_to_urgent_request(uuid,integer,boolean,text) from public,anon;
grant execute on function public.respond_to_urgent_request(uuid,integer,boolean,text) to authenticated;

create function private.owner_list_urgent_responses(p_request_id uuid,p_limit integer default 20,
p_after_created_at timestamptz default null,p_after_id uuid default null)
returns table(response_id uuid,status text,eta_minutes smallint,full_name text,graduation_year integer,contact_phone text,created_at timestamptz)
language plpgsql stable security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid());
begin
 if v_uid is null then raise exception 'unauthorized'; end if;
 if not exists(select 1 from public.urgent_requests u where u.id=p_request_id and u.owner_id=v_uid) then raise exception 'request_not_found'; end if;
 if (p_after_created_at is null)<>(p_after_id is null) then raise exception 'invalid_filter'; end if;
 return query select r.id,r.status,r.eta_minutes,r.responder_snapshot->>'full_name',
   (r.responder_snapshot->>'graduation_year')::integer,
   case when r.status='chosen' and exists(
     select 1 from public.urgent_requests u where u.id=r.request_id
       and u.status='matched' and u.matched_response_id=r.id
   ) then r.responder_snapshot->>'contact_phone' else null end,r.created_at
 from public.urgent_responses r where r.request_id=p_request_id and
   (p_after_created_at is null or (r.created_at,r.id)<(p_after_created_at,p_after_id))
 order by r.created_at desc,r.id desc limit least(greatest(coalesce(p_limit,20),1),50);
end; $$;
revoke all on function private.owner_list_urgent_responses(uuid,integer,timestamptz,uuid) from public,anon;
grant execute on function private.owner_list_urgent_responses(uuid,integer,timestamptz,uuid) to authenticated;
create function public.owner_list_urgent_responses(p_request_id uuid,p_limit integer default 20,p_after_created_at timestamptz default null,p_after_id uuid default null)
returns table(response_id uuid,status text,eta_minutes smallint,full_name text,graduation_year integer,contact_phone text,created_at timestamptz)
language sql stable set search_path='' as $$ select * from private.owner_list_urgent_responses(p_request_id,p_limit,p_after_created_at,p_after_id); $$;
revoke all on function public.owner_list_urgent_responses(uuid,integer,timestamptz,uuid) from public,anon;
grant execute on function public.owner_list_urgent_responses(uuid,integer,timestamptz,uuid) to authenticated;

create function private.owner_get_urgent_response_contact(p_response_id uuid)
returns text language plpgsql stable security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_phone text;
begin
 select r.responder_snapshot->>'contact_phone' into v_phone
 from public.urgent_responses r join public.urgent_requests u on u.id=r.request_id
 where r.id=p_response_id and r.status='chosen' and u.owner_id=v_uid
   and u.status='matched' and u.matched_response_id=r.id;
 if v_phone is null then raise exception 'response_not_found'; end if;
 return v_phone;
end; $$;
revoke all on function private.owner_get_urgent_response_contact(uuid) from public,anon;
grant execute on function private.owner_get_urgent_response_contact(uuid) to authenticated;
create function public.owner_get_urgent_response_contact(p_response_id uuid)
returns text language sql stable set search_path='' as $$
 select private.owner_get_urgent_response_contact(p_response_id);
$$;
revoke all on function public.owner_get_urgent_response_contact(uuid) from public,anon;
grant execute on function public.owner_get_urgent_response_contact(uuid) to authenticated;

create function private.choose_urgent_response(p_response_id uuid) returns void
language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_request_id uuid;
  v_response public.urgent_responses%rowtype; v_req public.urgent_requests%rowtype;
begin
 if v_uid is null then raise exception 'unauthorized'; end if;
 select r.request_id into v_request_id from public.urgent_responses r where r.id=p_response_id;
 if not found then raise exception 'response_not_found'; end if;
 select u.* into v_req from public.urgent_requests u where u.id=v_request_id for update;
 if v_req.owner_id<>v_uid then raise exception 'request_not_found'; end if;
 if v_req.status<>'live' or v_req.expires_at<=now() then raise exception 'invalid_state'; end if;
 select r.* into v_response from public.urgent_responses r
 where r.id=p_response_id and r.request_id=v_req.id for update;
 if not found or v_response.status<>'submitted' then raise exception 'invalid_state'; end if;
 update public.urgent_responses r set status=case when r.id=p_response_id then 'chosen' else 'rejected' end
 where r.request_id=v_req.id and r.status='submitted';
 update public.urgent_requests u set status='matched',matched_response_id=p_response_id where u.id=v_req.id;
 insert into public.urgent_audit(request_id,actor_id,action,data) values(v_req.id,v_uid,'response_chosen',jsonb_build_object('response_id',p_response_id));
end; $$;
revoke all on function private.choose_urgent_response(uuid) from public,anon;
grant execute on function private.choose_urgent_response(uuid) to authenticated;
create function public.choose_urgent_response(p_response_id uuid) returns void language sql set search_path=''
as $$ select private.choose_urgent_response(p_response_id); $$;
revoke all on function public.choose_urgent_response(uuid) from public,anon;
grant execute on function public.choose_urgent_response(uuid) to authenticated;

create function private.cancel_urgent_request(p_request_id uuid) returns void
language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_req public.urgent_requests%rowtype; v_has_response boolean;
begin
 select u.* into v_req from public.urgent_requests u where u.id=p_request_id for update;
 if not found or v_req.owner_id<>v_uid then raise exception 'request_not_found'; end if;
 if v_req.status not in ('awaiting_payment','live','matched') then raise exception 'invalid_state'; end if;
 select exists(select 1 from public.urgent_responses r where r.request_id=p_request_id and r.status<>'withdrawn') into v_has_response;
 if not v_has_response then
   if v_req.credit_subscription_id is not null then update public.subscriptions s set urgent_used=greatest(s.urgent_used-1,0) where s.id=v_req.credit_subscription_id;
   elsif v_req.payment_status='paid' then update public.urgent_requests u set payment_status='refund_due' where u.id=p_request_id; end if;
 end if;
 update public.urgent_responses r set status='rejected' where r.request_id=p_request_id and r.status='chosen';
 update public.urgent_requests u set status='cancelled' where u.id=p_request_id;
 insert into public.urgent_audit(request_id,actor_id,action) values(p_request_id,v_uid,'cancelled');
end; $$;
revoke all on function private.cancel_urgent_request(uuid) from public,anon;
grant execute on function private.cancel_urgent_request(uuid) to authenticated;
create function public.cancel_urgent_request(p_request_id uuid) returns void language sql set search_path=''
as $$ select private.cancel_urgent_request(p_request_id); $$;
revoke all on function public.cancel_urgent_request(uuid) from public,anon;
grant execute on function public.cancel_urgent_request(uuid) to authenticated;

create function private.withdraw_urgent_response(p_response_id uuid) returns void
language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid());
begin
 update public.urgent_responses r set status='withdrawn' where r.id=p_response_id and r.responder_id=v_uid and r.status='submitted';
 if not found then raise exception 'response_not_found'; end if;
end; $$;
revoke all on function private.withdraw_urgent_response(uuid) from public,anon;
grant execute on function private.withdraw_urgent_response(uuid) to authenticated;
create function public.withdraw_urgent_response(p_response_id uuid) returns void language sql set search_path=''
as $$ select private.withdraw_urgent_response(p_response_id); $$;
revoke all on function public.withdraw_urgent_response(uuid) from public,anon;
grant execute on function public.withdraw_urgent_response(uuid) to authenticated;

create function private.get_my_urgent_match(p_request_id uuid)
returns table(owner_contact_phone text,pharmacy_name text,area text,starts_at timestamptz,duration_hours smallint,fee_piasters integer)
language plpgsql stable security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid());
begin
 return query select u.owner_contact_phone,p.name,u.area,u.starts_at,u.duration_hours,u.fee_piasters
 from public.urgent_requests u join public.pharmacies p on p.id=u.pharmacy_id
 join public.urgent_responses r on r.id=u.matched_response_id
 where u.id=p_request_id and r.responder_id=v_uid and r.status='chosen' and u.status='matched';
 if not found then raise exception 'forbidden'; end if;
end; $$;
revoke all on function private.get_my_urgent_match(uuid) from public,anon;
grant execute on function private.get_my_urgent_match(uuid) to authenticated;
create function public.get_my_urgent_match(p_request_id uuid)
returns table(owner_contact_phone text,pharmacy_name text,area text,starts_at timestamptz,duration_hours smallint,fee_piasters integer)
language sql stable set search_path='' as $$ select * from private.get_my_urgent_match(p_request_id); $$;
revoke all on function public.get_my_urgent_match(uuid) from public,anon;
grant execute on function public.get_my_urgent_match(uuid) to authenticated;

create function private.my_urgent_requests(p_status text default null,p_limit integer default 20,
p_after_created_at timestamptz default null,p_after_id uuid default null)
returns setof public.urgent_requests language plpgsql stable security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid());
begin
 if v_uid is null then raise exception 'unauthorized'; end if;
 if p_status is not null and p_status not in ('awaiting_payment','live','matched','expired','cancelled','completed','no_show') then raise exception 'invalid_filter'; end if;
 if (p_after_created_at is null)<>(p_after_id is null) then raise exception 'invalid_filter'; end if;
 return query select u.* from public.urgent_requests u where u.owner_id=v_uid and (p_status is null or u.status=p_status)
 and (p_after_created_at is null or (u.created_at,u.id)<(p_after_created_at,p_after_id))
 order by u.created_at desc,u.id desc limit least(greatest(coalesce(p_limit,20),1),50);
end; $$;
revoke all on function private.my_urgent_requests(text,integer,timestamptz,uuid) from public,anon;
grant execute on function private.my_urgent_requests(text,integer,timestamptz,uuid) to authenticated;
create function public.my_urgent_requests(p_status text default null,p_limit integer default 20,p_after_created_at timestamptz default null,p_after_id uuid default null)
returns setof public.urgent_requests language sql stable set search_path='' as $$ select * from private.my_urgent_requests(p_status,p_limit,p_after_created_at,p_after_id); $$;
revoke all on function public.my_urgent_requests(text,integer,timestamptz,uuid) from public,anon;
grant execute on function public.my_urgent_requests(text,integer,timestamptz,uuid) to authenticated;

create function private.my_urgent_responses(p_limit integer default 20,p_after_created_at timestamptz default null,p_after_id uuid default null)
returns table(response_id uuid,request_id uuid,status text,eta_minutes smallint,pharmacy_name text,area text,starts_at timestamptz,expires_at timestamptz,fee_piasters integer,created_at timestamptz)
language plpgsql stable security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid());
begin
 if v_uid is null then raise exception 'unauthorized'; end if;
 if (p_after_created_at is null)<>(p_after_id is null) then raise exception 'invalid_filter'; end if;
 return query select r.id,u.id,r.status,r.eta_minutes,p.name,u.area,u.starts_at,u.expires_at,u.fee_piasters,r.created_at
 from public.urgent_responses r join public.urgent_requests u on u.id=r.request_id join public.pharmacies p on p.id=u.pharmacy_id
 where r.responder_id=v_uid and (p_after_created_at is null or (r.created_at,r.id)<(p_after_created_at,p_after_id))
 order by r.created_at desc,r.id desc limit least(greatest(coalesce(p_limit,20),1),50);
end; $$;
revoke all on function private.my_urgent_responses(integer,timestamptz,uuid) from public,anon;
grant execute on function private.my_urgent_responses(integer,timestamptz,uuid) to authenticated;
create function public.my_urgent_responses(p_limit integer default 20,p_after_created_at timestamptz default null,p_after_id uuid default null)
returns table(response_id uuid,request_id uuid,status text,eta_minutes smallint,pharmacy_name text,area text,starts_at timestamptz,expires_at timestamptz,fee_piasters integer,created_at timestamptz)
language sql stable set search_path='' as $$ select * from private.my_urgent_responses(p_limit,p_after_created_at,p_after_id); $$;
revoke all on function public.my_urgent_responses(integer,timestamptz,uuid) from public,anon;
grant execute on function public.my_urgent_responses(integer,timestamptz,uuid) to authenticated;

create function private.admin_list_urgent_payments(p_status text default 'awaiting',p_limit integer default 20,
p_after_created_at timestamptz default null,p_after_id uuid default null)
returns table(request_id uuid,pharmacy_name text,owner_full_name text,owner_contact_phone text,price_piasters integer,payment_reference text,created_at timestamptz)
language plpgsql stable security definer set search_path='' as $$
begin
 if not private.is_verification_admin() then raise exception 'forbidden'; end if;
 if p_status not in ('awaiting','refund_due') then raise exception 'invalid_filter'; end if;
 if (p_after_created_at is null)<>(p_after_id is null) then raise exception 'invalid_filter'; end if;
 return query select u.id,p.name,pr.full_name,u.owner_contact_phone,u.price_piasters,u.payment_reference,u.created_at
 from public.urgent_requests u join public.pharmacies p on p.id=u.pharmacy_id join public.profiles pr on pr.id=u.owner_id
 where u.payment_status=p_status and (p_after_created_at is null or (u.created_at,u.id)<(p_after_created_at,p_after_id))
 order by u.created_at desc,u.id desc limit least(greatest(coalesce(p_limit,20),1),50);
end; $$;
revoke all on function private.admin_list_urgent_payments(text,integer,timestamptz,uuid) from public,anon;
grant execute on function private.admin_list_urgent_payments(text,integer,timestamptz,uuid) to authenticated;
create function public.admin_list_urgent_payments(p_status text default 'awaiting',p_limit integer default 20,p_after_created_at timestamptz default null,p_after_id uuid default null)
returns table(request_id uuid,pharmacy_name text,owner_full_name text,owner_contact_phone text,price_piasters integer,payment_reference text,created_at timestamptz)
language sql stable set search_path='' as $$ select * from private.admin_list_urgent_payments(p_status,p_limit,p_after_created_at,p_after_id); $$;
revoke all on function public.admin_list_urgent_payments(text,integer,timestamptz,uuid) from public,anon;
grant execute on function public.admin_list_urgent_payments(text,integer,timestamptz,uuid) to authenticated;

create function private.admin_confirm_urgent_payment(p_request_id uuid) returns void
language plpgsql security definer set search_path='' as $$
declare v_req public.urgent_requests%rowtype;
begin
 if not private.is_verification_admin() then raise exception 'forbidden'; end if;
 select u.* into v_req from public.urgent_requests u where u.id=p_request_id for update;
 if not found then raise exception 'request_not_found'; end if;
 if v_req.status<>'awaiting_payment' or v_req.payment_status<>'awaiting' then raise exception 'invalid_state'; end if;
 if v_req.starts_at<=now() or v_req.created_at<=now()-interval '2 hours' then raise exception 'request_expired'; end if;
 update public.urgent_requests u set payment_status='paid' where u.id=p_request_id;
 perform private.make_urgent_request_live(p_request_id);
 insert into public.urgent_audit(request_id,actor_id,action) values(p_request_id,(select auth.uid()),'payment_confirmed');
end; $$;
revoke all on function private.admin_confirm_urgent_payment(uuid) from public,anon;
grant execute on function private.admin_confirm_urgent_payment(uuid) to authenticated;
create function public.admin_confirm_urgent_payment(p_request_id uuid) returns void language sql set search_path=''
as $$ select private.admin_confirm_urgent_payment(p_request_id); $$;
revoke all on function public.admin_confirm_urgent_payment(uuid) from public,anon;
grant execute on function public.admin_confirm_urgent_payment(uuid) to authenticated;

create function private.admin_mark_urgent_refunded(p_request_id uuid) returns void
language plpgsql security definer set search_path='' as $$
begin
 if not private.is_verification_admin() then raise exception 'forbidden'; end if;
 update public.urgent_requests u set payment_status='refunded' where u.id=p_request_id and u.payment_status='refund_due';
 if not found then raise exception 'invalid_state'; end if;
 insert into public.urgent_audit(request_id,actor_id,action) values(p_request_id,(select auth.uid()),'refund_marked');
end; $$;
revoke all on function private.admin_mark_urgent_refunded(uuid) from public,anon;
grant execute on function private.admin_mark_urgent_refunded(uuid) to authenticated;
create function public.admin_mark_urgent_refunded(p_request_id uuid) returns void language sql set search_path=''
as $$ select private.admin_mark_urgent_refunded(p_request_id); $$;
revoke all on function public.admin_mark_urgent_refunded(uuid) from public,anon;
grant execute on function public.admin_mark_urgent_refunded(uuid) to authenticated;

create function private.owner_mark_outcome(p_request_id uuid,p_outcome text) returns void
language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_req public.urgent_requests%rowtype; v_responder uuid;
begin
 if p_outcome not in ('completed','no_show') then raise exception 'invalid_outcome'; end if;
 if p_outcome='no_show' then
   select r.responder_id into v_responder from public.urgent_requests u
   join public.urgent_responses r on r.id=u.matched_response_id
   where u.id=p_request_id and u.owner_id=v_uid;
   if v_responder is null then raise exception 'request_not_found'; end if;
   perform 1 from public.profiles p where p.id=v_responder for update;
 end if;
 select u.* into v_req from public.urgent_requests u where u.id=p_request_id for update;
 if not found or v_req.owner_id<>v_uid then raise exception 'request_not_found'; end if;
 if v_req.status<>'matched' or v_req.starts_at>now() then raise exception 'invalid_state'; end if;
 update public.urgent_requests u set status=p_outcome where u.id=p_request_id;
 if p_outcome='no_show' then
   update public.profiles p set urgent_no_show_count=p.urgent_no_show_count+1 where p.id=v_responder;
 end if;
 insert into public.urgent_audit(request_id,actor_id,action) values(p_request_id,v_uid,p_outcome);
end; $$;
revoke all on function private.owner_mark_outcome(uuid,text) from public,anon;
grant execute on function private.owner_mark_outcome(uuid,text) to authenticated;
create function public.owner_mark_outcome(p_request_id uuid,p_outcome text) returns void language sql set search_path=''
as $$ select private.owner_mark_outcome(p_request_id,p_outcome); $$;
revoke all on function public.owner_mark_outcome(uuid,text) from public,anon;
grant execute on function public.owner_mark_outcome(uuid,text) to authenticated;

create function private.expire_urgent_requests() returns integer
language plpgsql security definer set search_path='' as $$
declare v_candidate record; v_req public.urgent_requests%rowtype;
  v_has boolean; v_count integer:=0;
begin
 for v_candidate in select u.id,u.owner_id,u.pharmacy_id from public.urgent_requests u where
   (u.status='live' and u.expires_at<=now()) or
   (u.status='awaiting_payment' and u.created_at<=now()-interval '2 hours') or
   (u.status='matched' and u.starts_at+pg_catalog.make_interval(hours=>u.duration_hours)+interval '48 hours'<=now())
   order by u.created_at,u.id limit 100
 loop
   perform 1 from public.profiles p where p.id=v_candidate.owner_id for update skip locked;
   if not found then continue; end if;
   perform 1 from public.pharmacies p where p.id=v_candidate.pharmacy_id for update skip locked;
   if not found then continue; end if;
   select u.* into v_req from public.urgent_requests u where u.id=v_candidate.id for update skip locked;
   if not found or not (
     (v_req.status='live' and v_req.expires_at<=now()) or
     (v_req.status='awaiting_payment' and v_req.created_at<=now()-interval '2 hours') or
     (v_req.status='matched' and v_req.starts_at+pg_catalog.make_interval(hours=>v_req.duration_hours)+interval '48 hours'<=now())
   ) then continue; end if;
   if v_req.status='awaiting_payment' then
     update public.urgent_requests u set status='cancelled' where u.id=v_req.id;
     insert into public.urgent_audit(request_id,action) values(v_req.id,'payment_expired');
   elsif v_req.status='matched' then
     update public.urgent_requests u set status='completed' where u.id=v_req.id;
     insert into public.urgent_audit(request_id,action) values(v_req.id,'auto_completed');
   else
     select exists(select 1 from public.urgent_responses r where r.request_id=v_req.id and r.status in ('submitted','chosen')) into v_has;
     if not v_has and v_req.credit_subscription_id is not null then
       update public.subscriptions s set urgent_used=greatest(s.urgent_used-1,0) where s.id=v_req.credit_subscription_id;
     elsif not v_has and v_req.payment_status='paid' then
       update public.urgent_requests u set payment_status='refund_due' where u.id=v_req.id;
     end if;
     update public.urgent_requests u set status='expired' where u.id=v_req.id;
     insert into public.urgent_audit(request_id,action,data) values(v_req.id,'expired',jsonb_build_object('had_response',v_has));
   end if;
   v_count:=v_count+1;
 end loop;
 return v_count;
end; $$;
revoke all on function private.expire_urgent_requests() from public,anon,authenticated;
grant execute on function private.expire_urgent_requests() to service_role;

comment on function private.make_urgent_request_live(uuid) is
  'The single transition that makes an urgent request live. Step 13b extends it with notification fan-out.';
comment on column public.urgent_requests.owner_contact_phone is
  'Private E.164 snapshot exposed only by get_my_urgent_match to the chosen responder.';
