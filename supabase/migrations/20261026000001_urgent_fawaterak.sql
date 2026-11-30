-- Step 13c: Online payment integration for urgent pharmacy requests via Fawaterak.

-- 1. Allow 'online' payment method
alter table public.urgent_requests drop constraint urgent_requests_payment_method_check;
alter table public.urgent_requests add constraint urgent_requests_payment_method_check
  check (payment_method in ('credit','manual','online'));

-- 2. Add Fawaterak tracking columns
alter table public.urgent_requests
  add column if not exists fawaterak_invoice_id bigint unique,
  add column if not exists fawaterak_invoice_key text;

-- 3. Grants
grant select (fawaterak_invoice_id, fawaterak_invoice_key) on public.urgent_requests to authenticated;

-- 4. RPC to attach invoice information from Edge Function
create or replace function private.attach_fawaterak_invoice(
  p_request_id uuid,
  p_invoice_id bigint,
  p_invoice_key text
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_req public.urgent_requests%rowtype;
begin
  select * into v_req from public.urgent_requests where id = p_request_id for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_req.status <> 'awaiting_payment' or v_req.payment_status <> 'awaiting' then
    raise exception 'invalid_state';
  end if;
  update public.urgent_requests
  set fawaterak_invoice_id = p_invoice_id,
      fawaterak_invoice_key = p_invoice_key,
      payment_method = 'online'
  where id = p_request_id;
end; $$;

revoke all on function private.attach_fawaterak_invoice(uuid, bigint, text) from public, anon, authenticated;
grant execute on function private.attach_fawaterak_invoice(uuid, bigint, text) to service_role;

-- 5. RPC to confirm payment via webhook (or verification edge function)
create or replace function private.confirm_urgent_online_payment(
  p_invoice_id bigint,
  p_amount_paid_piasters integer default null
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_req public.urgent_requests%rowtype;
begin
  select * into v_req from public.urgent_requests
  where fawaterak_invoice_id = p_invoice_id for update;
  if not found then raise exception 'request_not_found'; end if;

  -- Idempotent: if already paid, return id directly
  if v_req.payment_status = 'paid' then
    return v_req.id;
  end if;

  if v_req.status <> 'awaiting_payment' or v_req.payment_status <> 'awaiting' then
    raise exception 'invalid_state';
  end if;

  if p_amount_paid_piasters is not null and p_amount_paid_piasters < v_req.price_piasters then
    raise exception 'insufficient_amount';
  end if;

  if v_req.starts_at <= now() then
    raise exception 'request_expired';
  end if;

  update public.urgent_requests
  set payment_status = 'paid',
      payment_method = 'online'
  where id = v_req.id;

  perform private.make_urgent_request_live(v_req.id);

  insert into public.urgent_audit(request_id, actor_id, action)
  values(v_req.id, v_req.owner_id, 'online_payment_confirmed');

  return v_req.id;
end; $$;

revoke all on function private.confirm_urgent_online_payment(bigint, integer) from public, anon, authenticated;
grant execute on function private.confirm_urgent_online_payment(bigint, integer) to service_role;

-- 6. Lightweight RPC for owner to poll payment & live status
create or replace function private.get_urgent_payment_status(p_request_id uuid)
returns table(
  request_id uuid,
  status text,
  payment_status text,
  payment_method text,
  payment_reference text,
  price_piasters integer,
  fawaterak_invoice_id bigint
) language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  return query select
    u.id,
    u.status,
    u.payment_status,
    u.payment_method,
    u.payment_reference,
    u.price_piasters,
    u.fawaterak_invoice_id
  from public.urgent_requests u
  where u.id = p_request_id and u.owner_id = v_uid;
  if not found then raise exception 'request_not_found'; end if;
end; $$;

revoke all on function private.get_urgent_payment_status(uuid) from public, anon;
grant execute on function private.get_urgent_payment_status(uuid) to authenticated;

create or replace function public.get_urgent_payment_status(p_request_id uuid)
returns table(
  request_id uuid,
  status text,
  payment_status text,
  payment_method text,
  payment_reference text,
  price_piasters integer,
  fawaterak_invoice_id bigint
) language sql stable set search_path = '' as $$
  select * from private.get_urgent_payment_status(p_request_id);
$$;

revoke all on function public.get_urgent_payment_status(uuid) from public, anon;
grant execute on function public.get_urgent_payment_status(uuid) to authenticated;
