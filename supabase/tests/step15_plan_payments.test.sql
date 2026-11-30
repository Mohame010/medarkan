-- pgTAP coverage for the unified plan catalog and purchase orders.
begin;
select * from no_plan();

select has_table('public','plan_purchase_orders','Plan purchase orders exist');
select ok(
  (select relrowsecurity from pg_catalog.pg_class
   where oid = 'public.plan_purchase_orders'::regclass),
  'Plan purchase orders have RLS enabled'
);
select is((select price_piasters from public.plans where code='basic_week'),4900,
  'Practitioner starter price is seeded');
select is((select price_piasters from public.plans where code='owner_plus_month'),24900,
  'Owner plan price is seeded');
select is((select price_piasters from public.plans where code='consultant_pro_month'),19900,
  'Consultant plan price is seeded');

insert into auth.users(id,email) values
  ('15000000-0000-4000-8000-000000000001','step15-owner@example.com'),
  ('15000000-0000-4000-8000-000000000002','step15-other@example.com');
insert into public.user_roles(user_id,role) values
  ('15000000-0000-4000-8000-000000000001','pharmacist'),
  ('15000000-0000-4000-8000-000000000002','pharmacist');

insert into public.plan_purchase_orders(user_id,plan_id,amount_piasters)
select '15000000-0000-4000-8000-000000000001',p.id,p.price_piasters
from public.plans p where p.code='basic_week';

set local role anon;
select throws_ok(
  $$ select id from public.plan_purchase_orders $$,
  '42501',null,'Anon cannot read plan purchase orders'
);
reset role;

set local role authenticated;
select set_config('request.jwt.claim.sub','15000000-0000-4000-8000-000000000002',true);
select is((select count(*)::integer from public.plan_purchase_orders),0,
  'Another user cannot read the order');
select set_config('request.jwt.claim.sub','15000000-0000-4000-8000-000000000001',true);
select is((select count(*)::integer from public.plan_purchase_orders),1,
  'The order owner can read safe order metadata');
reset role;

select * from finish();
rollback;
