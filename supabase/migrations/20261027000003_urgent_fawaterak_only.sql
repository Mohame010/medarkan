-- Route every priced urgent request through Fawaterak and keep online payment
-- confirmation available only to the trusted Edge Functions.

drop index if exists public.uq_urgent_requests_active_pharmacy;
create unique index uq_urgent_requests_active_pharmacy
  on public.urgent_requests (pharmacy_id)
  where status in ('awaiting_payment','live');

update public.urgent_requests
set payment_reference=null
where payment_method='online' and payment_reference is not null;

create or replace function private.clear_online_urgent_payment_reference()
returns trigger language plpgsql set search_path='' as $$
begin
  if new.payment_method='online' then new.payment_reference:=null; end if;
  return new;
end; $$;
revoke all on function private.clear_online_urgent_payment_reference()
  from public,anon,authenticated;

drop trigger if exists clear_online_urgent_payment_reference on public.urgent_requests;
create trigger clear_online_urgent_payment_reference
before insert or update of payment_method,payment_reference on public.urgent_requests
for each row execute function private.clear_online_urgent_payment_reference();

revoke select (fawaterak_invoice_id,fawaterak_invoice_key)
  on public.urgent_requests from authenticated;

create or replace function public.attach_fawaterak_invoice(
  p_request_id uuid,p_invoice_id bigint,p_invoice_key text
) returns void language sql set search_path='' as $$
  select private.attach_fawaterak_invoice(p_request_id,p_invoice_id,p_invoice_key);
$$;
revoke all on function public.attach_fawaterak_invoice(uuid,bigint,text)
  from public,anon,authenticated;
grant execute on function public.attach_fawaterak_invoice(uuid,bigint,text)
  to service_role;

create or replace function public.confirm_urgent_online_payment(
  p_invoice_id bigint,p_amount_paid_piasters integer default null
) returns uuid language sql set search_path='' as $$
  select private.confirm_urgent_online_payment(p_invoice_id,p_amount_paid_piasters);
$$;
revoke all on function public.confirm_urgent_online_payment(bigint,integer)
  from public,anon,authenticated;
grant execute on function public.confirm_urgent_online_payment(bigint,integer)
  to service_role;

create or replace function private.admin_list_urgent_payments(
  p_status text default 'awaiting',p_limit integer default 20,
  p_after_created_at timestamptz default null,p_after_id uuid default null
) returns table(
  request_id uuid,pharmacy_name text,owner_full_name text,
  owner_contact_phone text,price_piasters integer,payment_reference text,
  created_at timestamptz
) language plpgsql stable security definer set search_path='' as $$
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  if p_status not in ('awaiting','refund_due') then raise exception 'invalid_filter'; end if;
  if (p_after_created_at is null)<>(p_after_id is null) then raise exception 'invalid_filter'; end if;
  return query select u.id,p.name,pr.full_name,u.owner_contact_phone,
    u.price_piasters,u.payment_reference,u.created_at
  from public.urgent_requests u
  join public.pharmacies p on p.id=u.pharmacy_id
  join public.profiles pr on pr.id=u.owner_id
  where u.payment_status=p_status
    and (p_status='refund_due' or u.payment_method='manual')
    and (p_after_created_at is null or
      (u.created_at,u.id)<(p_after_created_at,p_after_id))
  order by u.created_at desc,u.id desc
  limit least(greatest(coalesce(p_limit,20),1),50);
end; $$;
revoke all on function private.admin_list_urgent_payments(text,integer,timestamptz,uuid)
  from public,anon;
grant execute on function private.admin_list_urgent_payments(text,integer,timestamptz,uuid)
  to authenticated;

create or replace function private.admin_confirm_urgent_payment(p_request_id uuid)
returns void language plpgsql security definer set search_path='' as $$
declare v_req public.urgent_requests%rowtype;
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  select u.* into v_req from public.urgent_requests u
    where u.id=p_request_id for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_req.payment_method<>'manual' or v_req.status<>'awaiting_payment'
    or v_req.payment_status<>'awaiting' then raise exception 'invalid_state'; end if;
  if v_req.starts_at<=now() or v_req.created_at<=now()-interval '2 hours'
    then raise exception 'request_expired'; end if;
  update public.urgent_requests u set payment_status='paid' where u.id=p_request_id;
  perform private.make_urgent_request_live(p_request_id);
  insert into public.urgent_audit(request_id,actor_id,action)
    values(p_request_id,(select auth.uid()),'payment_confirmed');
end; $$;
revoke all on function private.admin_confirm_urgent_payment(uuid) from public,anon;
grant execute on function private.admin_confirm_urgent_payment(uuid) to authenticated;
