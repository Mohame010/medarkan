begin;

select plan(6);

insert into auth.users (id, phone)
values
  ('77777777-7777-7777-7777-777777777777', '+201000000001'),
  ('88888888-8888-8888-8888-888888888888', '+201000000002')
on conflict (id) do nothing;

insert into public.user_roles (user_id, role)
values ('77777777-7777-7777-7777-777777777777', 'pharmacist')
on conflict (user_id, role) do nothing;

set local role anon;

select has_function(
  'public',
  'is_phone_registered',
  array['text'],
  'phone registration check RPC exists'
);

select ok(
  public.is_phone_registered('+201000000001'),
  'returns true when the phone owner has a completed registration'
);

select ok(
  public.is_phone_registered('01000000001'),
  'normalizes a local Egyptian phone before checking registration'
);

select ok(
  public.is_phone_registered('٠١٠٠٠٠٠٠٠٠١'),
  'normalizes Arabic-Indic digits before checking registration'
);

select ok(
  not public.is_phone_registered('+201000000002'),
  'returns false when the auth user has no role yet'
);

select ok(
  not public.is_phone_registered('+201000000003'),
  'returns false for an unknown phone'
);

select * from finish();
rollback;
