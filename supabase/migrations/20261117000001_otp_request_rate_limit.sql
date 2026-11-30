-- Limit each normalized phone number or email address to three OTP sends in a
-- rolling one-hour window. Reservations are created before contacting Auth so
-- concurrent requests cannot exceed the cap.

create extension if not exists pgcrypto with schema extensions;

create table if not exists private.otp_request_reservations (
  id uuid primary key default gen_random_uuid(),
  target_hash text not null,
  channel text not null check (channel in ('phone', 'email')),
  status text not null default 'reserved'
    check (status in ('reserved', 'sent')),
  created_at timestamptz not null default clock_timestamp(),
  confirmed_at timestamptz
);

create index if not exists otp_request_reservations_target_created_idx
  on private.otp_request_reservations (target_hash, created_at);

revoke all on table private.otp_request_reservations
  from public, anon, authenticated;

create or replace function public.reserve_otp_request(
  p_identifier text,
  p_channel text
) returns table(
  allowed boolean,
  reservation_id uuid,
  retry_after_seconds integer
) language plpgsql
security definer
set search_path = ''
as $$
declare
  v_identifier text;
  v_channel text := lower(trim(p_channel));
  v_target_hash text;
  v_now timestamptz := clock_timestamp();
  v_oldest timestamptz;
  v_reservation_id uuid;
begin
  if v_channel not in ('phone', 'email') then
    raise exception 'invalid_otp_channel' using errcode = '22023';
  end if;

  v_identifier := case
    when v_channel = 'email' then lower(trim(p_identifier))
    else trim(p_identifier)
  end;

  if v_identifier is null
     or (v_channel = 'phone' and v_identifier !~ '^\+[1-9][0-9]{7,14}$')
     or (v_channel = 'email' and v_identifier !~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$')
  then
    raise exception 'invalid_otp_identifier' using errcode = '22023';
  end if;

  v_target_hash := encode(
    extensions.digest(v_channel || ':' || v_identifier, 'sha256'),
    'hex'
  );

  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(v_target_hash, 0)
  );

  delete from private.otp_request_reservations r
  where r.target_hash = v_target_hash
    and r.created_at <= v_now - interval '1 hour';

  select min(r.created_at)
    into v_oldest
  from private.otp_request_reservations r
  where r.target_hash = v_target_hash
    and r.created_at > v_now - interval '1 hour';

  if (
    select count(*)
    from private.otp_request_reservations r
    where r.target_hash = v_target_hash
      and r.created_at > v_now - interval '1 hour'
  ) >= 3 then
    return query select
      false,
      null::uuid,
      greatest(
        1,
        ceil(extract(epoch from (v_oldest + interval '1 hour' - v_now)))::integer
      );
    return;
  end if;

  insert into private.otp_request_reservations(target_hash, channel)
  values (v_target_hash, v_channel)
  returning id into v_reservation_id;

  return query select true, v_reservation_id, 0;
end;
$$;

create or replace function public.confirm_otp_request(
  p_reservation_id uuid
) returns void
language sql
security definer
set search_path = ''
as $$
  update private.otp_request_reservations
  set status = 'sent', confirmed_at = clock_timestamp()
  where id = p_reservation_id and status = 'reserved';
$$;

create or replace function public.release_otp_request(
  p_reservation_id uuid
) returns void
language sql
security definer
set search_path = ''
as $$
  delete from private.otp_request_reservations
  where id = p_reservation_id and status = 'reserved';
$$;

revoke all on function public.reserve_otp_request(text, text)
  from public, anon, authenticated;
revoke all on function public.confirm_otp_request(uuid)
  from public, anon, authenticated;
revoke all on function public.release_otp_request(uuid)
  from public, anon, authenticated;

grant execute on function public.reserve_otp_request(text, text)
  to anon, authenticated;
grant execute on function public.confirm_otp_request(uuid)
  to anon, authenticated;
grant execute on function public.release_otp_request(uuid)
  to anon, authenticated;

-- The email Edge Function uses the service role to enforce the same limiter.
grant execute on function public.reserve_otp_request(text, text)
  to service_role;
grant execute on function public.confirm_otp_request(uuid)
  to service_role;
grant execute on function public.release_otp_request(uuid)
  to service_role;
