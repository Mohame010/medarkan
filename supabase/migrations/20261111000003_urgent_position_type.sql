alter table public.urgent_requests
  add column if not exists position_type text not null default 'pharmacist'
  check (position_type in ('pharmacist','responsible_manager'));

create function private.create_urgent_coverage_request(
  p_pharmacy_id uuid,
  p_area text,
  p_starts_at timestamptz,
  p_duration_hours integer,
  p_fee_piasters integer,
  p_position_type text,
  p_contact_phone text default null
) returns table(
  request_id uuid,
  status text,
  payment_status text,
  payment_reference text,
  price_piasters integer
)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_created record;
begin
  if p_position_type not in ('pharmacist','responsible_manager') then
    raise exception 'invalid_position_type';
  end if;
  select * into v_created
  from private.create_urgent_request(
    p_pharmacy_id,p_area,p_starts_at,p_duration_hours,
    p_fee_piasters,p_contact_phone
  );
  update public.urgent_requests
  set position_type = p_position_type
  where id = v_created.request_id;
  return query select
    v_created.request_id,
    v_created.status,
    v_created.payment_status,
    v_created.payment_reference,
    v_created.price_piasters;
end;
$$;
revoke all on function private.create_urgent_coverage_request(
  uuid,text,timestamptz,integer,integer,text,text
) from public,anon;
grant execute on function private.create_urgent_coverage_request(
  uuid,text,timestamptz,integer,integer,text,text
) to authenticated;

create function public.create_urgent_coverage_request(
  p_pharmacy_id uuid,
  p_area text,
  p_starts_at timestamptz,
  p_duration_hours integer,
  p_fee_piasters integer,
  p_position_type text,
  p_contact_phone text default null
) returns table(
  request_id uuid,
  status text,
  payment_status text,
  payment_reference text,
  price_piasters integer
)
language sql
set search_path = ''
as $$
  select * from private.create_urgent_coverage_request(
    p_pharmacy_id,p_area,p_starts_at,p_duration_hours,
    p_fee_piasters,p_position_type,p_contact_phone
  );
$$;
revoke all on function public.create_urgent_coverage_request(
  uuid,text,timestamptz,integer,integer,text,text
) from public,anon;
grant execute on function public.create_urgent_coverage_request(
  uuid,text,timestamptz,integer,integer,text,text
) to authenticated;
