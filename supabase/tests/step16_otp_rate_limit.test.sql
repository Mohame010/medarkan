-- pgTAP coverage for the per-identifier OTP rolling-window limiter.
begin;
select * from no_plan();

select ok(
  not has_table_privilege(
    'anon',
    'private.otp_request_reservations',
    'select,insert,update,delete'
  ),
  'Anonymous clients cannot access OTP reservation rows directly'
);
select ok(
  has_function_privilege(
    'anon',
    'public.reserve_otp_request(text,text)',
    'execute'
  ),
  'Pre-authentication clients can reserve an OTP send'
);
select ok(
  has_function_privilege(
    'service_role',
    'public.reserve_otp_request(text,text)',
    'execute'
  ),
  'The email Edge Function can enforce the authoritative OTP limit'
);

set local role anon;
create temporary table otp_test_results(
  allowed boolean,
  reservation_id uuid,
  retry_after_seconds integer
);

insert into otp_test_results
select * from public.reserve_otp_request('+201099999991', 'phone');
insert into otp_test_results
select * from public.reserve_otp_request('+201099999991', 'phone');
insert into otp_test_results
select * from public.reserve_otp_request('+201099999991', 'phone');

select is(
  (select count(*)::integer from otp_test_results where allowed),
  3,
  'The first three OTP reservations are allowed'
);

insert into otp_test_results
select * from public.reserve_otp_request('+201099999991', 'phone');

select is(
  (select allowed from otp_test_results order by ctid desc limit 1),
  false,
  'The fourth OTP reservation inside the hour is blocked'
);
select ok(
  (select retry_after_seconds > 0
   from otp_test_results order by ctid desc limit 1),
  'A blocked request returns a positive retry time'
);

select public.release_otp_request(
  (select reservation_id from otp_test_results
   where reservation_id is not null order by ctid limit 1)
);
select is(
  (select allowed
   from public.reserve_otp_request('+201099999991', 'phone')),
  true,
  'A failed send can release its reservation'
);

select is(
  (select allowed
   from public.reserve_otp_request('separate@example.com', 'email')),
  true,
  'Different identifiers have independent limits'
);
reset role;

select * from finish();
rollback;
