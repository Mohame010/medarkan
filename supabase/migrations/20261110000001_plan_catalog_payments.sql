-- Unified role-aware plan catalog and Fawaterak-backed plan purchases.

update public.plans set price_piasters = 4900 where code = 'basic_week';
update public.plans set price_piasters = 12900 where code = 'pro_month';
update public.plans set price_piasters = 24900 where code = 'owner_plus_month';
update public.plans set price_piasters = 49900 where code = 'owner_pro_month';
update public.plans set price_piasters = 19900 where code = 'consultant_pro_month';
update public.plans set price_piasters = 49900 where code = 'consultant_premium_month';

create table public.plan_purchase_orders (
  id uuid primary key default extensions.gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  plan_id smallint not null references public.plans(id),
  amount_piasters integer not null check (amount_piasters > 0),
  status text not null default 'pending'
    check (status in ('pending', 'paid', 'failed', 'cancelled', 'expired')),
  fawaterak_invoice_id bigint unique,
  fawaterak_invoice_key text,
  payment_url text,
  subscription_id uuid unique references public.subscriptions(id),
  paid_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint plan_purchase_orders_invoice_pair check (
    (fawaterak_invoice_id is null) = (fawaterak_invoice_key is null)
  ),
  constraint plan_purchase_orders_paid_pair check (
    (status = 'paid') = (paid_at is not null and subscription_id is not null)
  )
);

create unique index uq_plan_purchase_orders_pending
  on public.plan_purchase_orders (user_id, plan_id)
  where status = 'pending';
create index idx_plan_purchase_orders_user_created
  on public.plan_purchase_orders (user_id, created_at desc, id desc);
create index idx_plan_purchase_orders_plan_id
  on public.plan_purchase_orders (plan_id);

create trigger set_plan_purchase_orders_updated_at
  before update on public.plan_purchase_orders
  for each row execute function private.set_updated_at();

alter table public.plan_purchase_orders enable row level security;
revoke all on public.plan_purchase_orders from public, anon, authenticated;
grant select, insert, update on public.plan_purchase_orders to service_role;
grant select (
  id, user_id, plan_id, amount_piasters, status,
  subscription_id, paid_at, created_at, updated_at
) on public.plan_purchase_orders to authenticated;
create policy plan_purchase_orders_select_own on public.plan_purchase_orders
  for select to authenticated
  using (user_id = (select auth.uid()));

create function private.list_my_available_plans()
returns table(
  code text,
  audience text,
  name_ar text,
  name_en text,
  applications_included integer,
  urgent_included integer,
  proposals_included integer,
  duration_days integer,
  price_piasters integer
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  return query
  select p.code, p.audience, p.name_ar, p.name_en,
    p.applications_included, p.urgent_included, p.proposals_included,
    p.duration_days, p.price_piasters
  from public.plans as p
  where p.is_active = true
    and p.price_piasters > 0
    and exists (
      select 1 from public.user_roles as r
      where r.user_id = v_uid and (
        (p.audience = 'practitioner' and r.role in ('intern', 'pharmacist'))
        or (p.audience = 'owner' and r.role = 'pharmacy_owner')
        or (p.audience = 'consultant' and r.role = 'legal_consultant')
      )
    )
  order by p.audience, p.price_piasters, p.id;
end;
$$;
revoke all on function private.list_my_available_plans()
  from public, anon, authenticated, service_role;
grant execute on function private.list_my_available_plans() to authenticated;

create function public.list_my_available_plans()
returns table(
  code text,
  audience text,
  name_ar text,
  name_en text,
  applications_included integer,
  urgent_included integer,
  proposals_included integer,
  duration_days integer,
  price_piasters integer
)
language sql
stable
set search_path = ''
as $$ select * from private.list_my_available_plans(); $$;
revoke all on function public.list_my_available_plans()
  from public, anon, authenticated;
grant execute on function public.list_my_available_plans() to authenticated;

create function private.list_my_active_subscriptions(p_limit integer default 20)
returns table(
  subscription_id uuid,
  plan_code text,
  audience text,
  name_ar text,
  name_en text,
  applications_limit integer,
  applications_used integer,
  urgent_limit integer,
  urgent_used integer,
  proposals_limit integer,
  proposals_used integer,
  starts_at timestamptz,
  ends_at timestamptz
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if p_limit < 1 or p_limit > 20 then raise exception 'invalid_limit'; end if;
  return query
  select s.id, p.code, p.audience, p.name_ar, p.name_en,
    s.applications_limit, s.applications_used,
    s.urgent_limit, s.urgent_used,
    s.proposals_limit, s.proposals_used,
    s.starts_at, s.ends_at
  from public.subscriptions as s
  join public.plans as p on p.id = s.plan_id
  where s.user_id = v_uid and s.status = 'active' and s.ends_at > now()
  order by s.ends_at, s.id
  limit p_limit;
end;
$$;
revoke all on function private.list_my_active_subscriptions(integer)
  from public, anon, authenticated, service_role;
grant execute on function private.list_my_active_subscriptions(integer)
  to authenticated;

create function public.list_my_active_subscriptions(p_limit integer default 20)
returns table(
  subscription_id uuid,
  plan_code text,
  audience text,
  name_ar text,
  name_en text,
  applications_limit integer,
  applications_used integer,
  urgent_limit integer,
  urgent_used integer,
  proposals_limit integer,
  proposals_used integer,
  starts_at timestamptz,
  ends_at timestamptz
)
language sql
stable
set search_path = ''
as $$ select * from private.list_my_active_subscriptions(p_limit); $$;
revoke all on function public.list_my_active_subscriptions(integer)
  from public, anon, authenticated;
grant execute on function public.list_my_active_subscriptions(integer)
  to authenticated;

create function private.create_plan_purchase_order(
  p_user_id uuid,
  p_plan_code text
)
returns table(
  order_id uuid,
  plan_name_ar text,
  plan_name_en text,
  amount_piasters integer,
  payment_url text,
  invoice_id bigint
)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_plan public.plans%rowtype;
  v_order public.plan_purchase_orders%rowtype;
  v_has_role boolean;
begin
  if p_user_id is null then raise exception 'user_not_found'; end if;
  select p.* into v_plan from public.plans as p
  where p.code = p_plan_code and p.is_active = true and p.price_piasters > 0;
  if not found then raise exception 'plan_not_found'; end if;

  select exists (
    select 1 from public.user_roles as r
    where r.user_id = p_user_id and (
      (v_plan.audience = 'practitioner' and r.role in ('intern', 'pharmacist'))
      or (v_plan.audience = 'owner' and r.role = 'pharmacy_owner')
      or (v_plan.audience = 'consultant' and r.role = 'legal_consultant')
    )
  ) into v_has_role;
  if not v_has_role then raise exception 'subscription_role_mismatch'; end if;

  update public.plan_purchase_orders as o
  set status = 'expired'
  where o.user_id = p_user_id and o.plan_id = v_plan.id
    and o.status = 'pending' and o.fawaterak_invoice_id is null
    and o.created_at <= now() - interval '24 hours';

  select o.* into v_order from public.plan_purchase_orders as o
  where o.user_id = p_user_id and o.plan_id = v_plan.id and o.status = 'pending'
  for update;

  if not found then
    insert into public.plan_purchase_orders(user_id, plan_id, amount_piasters)
    values (p_user_id, v_plan.id, v_plan.price_piasters)
    on conflict (user_id, plan_id) where status = 'pending' do nothing
    returning * into v_order;
    if not found then
      select o.* into v_order from public.plan_purchase_orders as o
      where o.user_id = p_user_id and o.plan_id = v_plan.id
        and o.status = 'pending'
      for update;
    end if;
  end if;

  return query select v_order.id, v_plan.name_ar, v_plan.name_en,
    v_order.amount_piasters, v_order.payment_url,
    v_order.fawaterak_invoice_id;
end;
$$;
revoke all on function private.create_plan_purchase_order(uuid,text)
  from public, anon, authenticated, service_role;
grant execute on function private.create_plan_purchase_order(uuid,text)
  to service_role;

create function public.create_plan_purchase_order_for_service(
  p_user_id uuid,
  p_plan_code text
)
returns table(
  order_id uuid,
  plan_name_ar text,
  plan_name_en text,
  amount_piasters integer,
  payment_url text,
  invoice_id bigint
)
language sql
set search_path = ''
as $$ select * from private.create_plan_purchase_order(p_user_id,p_plan_code); $$;
revoke all on function public.create_plan_purchase_order_for_service(uuid,text)
  from public, anon, authenticated;
grant execute on function public.create_plan_purchase_order_for_service(uuid,text)
  to service_role;

create function private.attach_plan_fawaterak_invoice(
  p_order_id uuid,
  p_invoice_id bigint,
  p_invoice_key text,
  p_payment_url text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_invoice_id <= 0 or nullif(btrim(p_invoice_key), '') is null
    or p_payment_url !~ '^https://' then
    raise exception 'invalid_invoice';
  end if;
  update public.plan_purchase_orders as o
  set fawaterak_invoice_id = p_invoice_id,
      fawaterak_invoice_key = p_invoice_key,
      payment_url = p_payment_url
  where o.id = p_order_id and o.status = 'pending'
    and o.fawaterak_invoice_id is null;
  if not found then raise exception 'order_not_found'; end if;
end;
$$;
revoke all on function private.attach_plan_fawaterak_invoice(uuid,bigint,text,text)
  from public, anon, authenticated, service_role;
grant execute on function private.attach_plan_fawaterak_invoice(uuid,bigint,text,text)
  to service_role;

create function public.attach_plan_fawaterak_invoice_for_service(
  p_order_id uuid,
  p_invoice_id bigint,
  p_invoice_key text,
  p_payment_url text
)
returns void
language sql
set search_path = ''
as $$
  select private.attach_plan_fawaterak_invoice(
    p_order_id,p_invoice_id,p_invoice_key,p_payment_url
  );
$$;
revoke all on function public.attach_plan_fawaterak_invoice_for_service(uuid,bigint,text,text)
  from public, anon, authenticated;
grant execute on function public.attach_plan_fawaterak_invoice_for_service(uuid,bigint,text,text)
  to service_role;

create function private.confirm_plan_online_payment(p_invoice_id bigint)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_order public.plan_purchase_orders%rowtype;
  v_plan public.plans%rowtype;
  v_subscription_id uuid;
begin
  select o.* into v_order from public.plan_purchase_orders as o
  where o.fawaterak_invoice_id = p_invoice_id for update;
  if not found then raise exception 'order_not_found'; end if;
  if v_order.status = 'paid' then return v_order.subscription_id; end if;
  if v_order.status <> 'pending' then raise exception 'invalid_order_state'; end if;

  select p.* into v_plan from public.plans as p where p.id = v_order.plan_id;
  perform 1 from public.profiles as p where p.id = v_order.user_id for update;
  if not found then raise exception 'user_not_found'; end if;

  insert into public.subscriptions(
    user_id, plan_id, status,
    applications_limit, applications_used,
    urgent_limit, urgent_used,
    proposals_limit, proposals_used,
    starts_at, ends_at, granted_note
  ) values (
    v_order.user_id, v_plan.id, 'active',
    v_plan.applications_included, 0,
    v_plan.urgent_included, 0,
    v_plan.proposals_included, 0,
    now(), now() + pg_catalog.make_interval(days => v_plan.duration_days),
    'fawaterak:' || p_invoice_id::text
  ) returning id into v_subscription_id;

  update public.plan_purchase_orders as o
  set status = 'paid', paid_at = now(), subscription_id = v_subscription_id
  where o.id = v_order.id;
  return v_subscription_id;
end;
$$;
revoke all on function private.confirm_plan_online_payment(bigint)
  from public, anon, authenticated, service_role;
grant execute on function private.confirm_plan_online_payment(bigint)
  to service_role;

create function public.confirm_plan_online_payment_for_service(p_invoice_id bigint)
returns uuid
language sql
set search_path = ''
as $$ select private.confirm_plan_online_payment(p_invoice_id); $$;
revoke all on function public.confirm_plan_online_payment_for_service(bigint)
  from public, anon, authenticated;
grant execute on function public.confirm_plan_online_payment_for_service(bigint)
  to service_role;
