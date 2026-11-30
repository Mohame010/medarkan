-- pgTAP coverage for Step 14a legal-consultant database objects.
begin;
select * from no_plan();

select has_table('public','bar_branches','Bar branches lookup exists');
select has_table('public','legal_specialties','Legal specialties lookup exists');
select has_table('public','consultant_profiles','Consultant profiles exist');
select has_table('public','consultant_specialties','Consultant specialties exist');
select has_column('public','plans','proposals_included','Plans copy proposal allowance');
select has_column('public','subscriptions','proposals_limit','Subscriptions copy proposal limit');
select has_column('public','subscriptions','proposals_used','Subscriptions track proposal use');
select like(
  (select pg_get_constraintdef(oid) from pg_catalog.pg_constraint
    where conname='user_roles_role_check'),
  '%legal_consultant%',
  'User role constraint accepts legal consultants'
);

select ok(c.relrowsecurity, 'RLS enabled on ' || c.relname)
from pg_catalog.pg_class as c
join pg_catalog.pg_namespace as n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relname in (
  'bar_branches','legal_specialties','consultant_profiles','consultant_specialties'
);

select is((select count(*)::integer from public.legal_specialties),10,
  'All ten stable specialty codes are seeded');
select results_eq(
  $$ select code from public.legal_specialties order by sort_order $$,
  $$ values
    ('pharmacy_licensing_regulation'::text),
    ('inspections_administrative_reports'::text),
    ('lease_property'::text),('employment_labor'::text),
    ('companies_partnerships'::text),('tax_insurance'::text),
    ('commercial_disputes_compensation'::text),
    ('drug_law_criminal'::text),('general_civil'::text),('other'::text) $$,
  'Specialty stable codes and order match the contract'
);

insert into public.bar_branches (id,name_ar,name_en,is_active)
overriding system value values
  (1401,'نقابة اختبار القاهرة','Cairo Test Bar',true),
  (1402,'نقابة اختبار غير نشطة','Inactive Test Bar',false);
insert into public.universities (id,name_ar,name_en,governorate_id,is_active)
overriding system value values
  (1401,'جامعة اختبار 14','Step 14 Test University',1,true)
on conflict (id) do nothing;

insert into auth.users (id,email) values
  ('14000000-0000-4000-8000-000000000001','step14a-1@example.com'),
  ('14000000-0000-4000-8000-000000000002','step14a-2@example.com'),
  ('14000000-0000-4000-8000-000000000003','step14a-3@example.com'),
  ('14000000-0000-4000-8000-000000000004','step14a-4@example.com'),
  ('14000000-0000-4000-8000-000000000005','step14a-5@example.com'),
  ('14000000-0000-4000-8000-000000000006','step14a-6@example.com'),
  ('14000000-0000-4000-8000-000000000007','step14a-7@example.com'),
  ('14000000-0000-4000-8000-000000000008','step14a-8@example.com'),
  ('14000000-0000-4000-8000-000000000009','step14a-9@example.com'),
  ('14000000-0000-4000-8000-000000000010','step14a-10@example.com'),
  ('14000000-0000-4000-8000-000000000011','step14a-11@example.com')
on conflict (id) do nothing;

select ok(not has_function_privilege(
  'anon','public.register_legal_consultant(text,smallint,text,smallint,text,smallint,text[],text,integer,boolean)','execute'),
  'Anon cannot execute consultant registration');
select ok(not has_function_privilege(
  'anon','public.update_my_consultant_profile(text[],text,integer)','execute'),
  'Anon cannot execute consultant update');
select ok(not has_function_privilege(
  'authenticated','private.consultant_proposal_constants()','execute'),
  'Clients cannot execute proposal constants');
select ok(not has_function_privilege(
  'anon','private.validate_consultant_bio(text)','execute'),
  'Anon cannot execute consultant validation helpers');
select results_eq(
  $$select count(*)::integer from information_schema.routine_privileges
    where grantee='PUBLIC' and routine_schema in ('public','private')
      and routine_name in (
        'add_my_role','remove_my_role','check_consultant_registration_year',
        'validate_consultant_specialties','validate_consultant_bio',
        'consultant_proposal_constants','register_legal_consultant',
        'update_my_consultant_profile','grant_subscription'
      )$$,
  $$values(0)$$,
  'PUBLIC has no execute grant on any Step 14a function'
);
select results_eq(
  $$select count(*)::integer from information_schema.routine_privileges
    where grantee='anon' and routine_schema in ('public','private')
      and routine_name in (
        'add_my_role','remove_my_role','check_consultant_registration_year',
        'validate_consultant_specialties','validate_consultant_bio',
        'consultant_proposal_constants','register_legal_consultant',
        'update_my_consultant_profile','grant_subscription'
      )$$,
  $$values(0)$$,
  'Anon has no execute grant on any Step 14a function'
);

set local role anon;
select throws_ok($$select count(*) from public.consultant_profiles$$,'42501',null,
  'Anon cannot read consultant profiles');
select throws_ok($$select count(*) from public.consultant_specialties$$,'42501',null,
  'Anon cannot read consultant specialties');
select is((select count(*)::integer from public.bar_branches),1,
  'Anon reads only active bar branches');
select is((select count(*)::integer from public.legal_specialties),10,
  'Anon reads active legal specialties');
select throws_ok(
  $$insert into public.bar_branches(name_ar,name_en) values('ممنوع','Denied')$$,
  '42501',null,'Anon cannot write bar branches');

set local role authenticated;
set local "request.jwt.claims" to '{"role":"authenticated"}';
select throws_ok(
  $$insert into public.bar_branches(name_ar,name_en) values('ممنوع للمستخدم','Authenticated denied')$$,
  '42501',null,'Authenticated clients cannot write bar branches');
select throws_ok(
  $$update public.legal_specialties set is_active=false where code='other'$$,
  '42501',null,'Authenticated clients cannot write legal specialties');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-1',1401::smallint,'primary_courts',2020::smallint,array['other'],'',10000,true)$$,
  null,'unauthorized','Missing auth subject is unauthorized');

set local role postgres;
delete from public.profiles where id='14000000-0000-4000-8000-000000000011';
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"14000000-0000-4000-8000-000000000011","role":"authenticated"}';
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-11',1401::smallint,'primary_courts',2020::smallint,array['other'],'',10000,true)$$,
  null,'profile_missing','Missing profile is rejected before validation');

set local role postgres;
insert into public.user_roles(user_id,role)
values('14000000-0000-4000-8000-000000000002','intern');
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"14000000-0000-4000-8000-000000000002","role":"authenticated"}';
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-2',1401::smallint,'primary_courts',2020::smallint,array['other'],'',10000,true)$$,
  null,'already_registered','Any existing role blocks consultant registration');

set local "request.jwt.claims" to '{"sub":"14000000-0000-4000-8000-000000000003","role":"authenticated"}';
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد',1::smallint,'BAR-3',1401::smallint,'primary_courts',2020::smallint,array['other'],'',10000,true)$$,
  null,'invalid_name','Invalid name has the stable error');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAD@3',1401::smallint,'primary_courts',2020::smallint,array['other'],'',10000,true)$$,
  null,'invalid_bar_number','Invalid bar number is remapped to its stable error');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',999::smallint,'BAR-3',1401::smallint,'primary_courts',2020::smallint,array['other'],'',10000,true)$$,
  null,'unknown_reference','Unknown governorate is rejected');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1402::smallint,'primary_courts',2020::smallint,array['other'],'',10000,true)$$,
  null,'unknown_reference','Inactive bar branch is rejected');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1401::smallint,'supreme',2020::smallint,array['other'],'',10000,true)$$,
  null,'invalid_bar_grade','Invalid bar grade is rejected');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1401::smallint,'primary_courts',1959::smallint,array['other'],'',10000,true)$$,
  null,'invalid_year','Year before 1960 is rejected');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1401::smallint,'primary_courts',(extract(year from (now() at time zone 'Africa/Cairo'))::smallint+1)::smallint,array['other'],'',10000,true)$$,
  null,'invalid_year','Future Cairo year is rejected');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1401::smallint,'primary_courts',2020::smallint,array[]::text[],'',10000,true)$$,
  null,'invalid_specialties','At least one specialty is required');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1401::smallint,'primary_courts',2020::smallint,array['other','other'],'',10000,true)$$,
  null,'invalid_specialties','Duplicate specialties are rejected');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1401::smallint,'primary_courts',2020::smallint,array['other','general_civil','employment_labor','lease_property','tax_insurance','drug_law_criminal'],'',10000,true)$$,
  null,'invalid_specialties','More than five specialties are rejected');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1401::smallint,'primary_courts',2020::smallint,array['unknown'],'',10000,true)$$,
  null,'invalid_specialties','Unknown specialties are rejected');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1401::smallint,'primary_courts',2020::smallint,array['other'],repeat('أ',301),10000,true)$$,
  null,'invalid_bio','Bio over 300 characters is rejected');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1401::smallint,'primary_courts',2020::smallint,array['other'],E'سطر\nثان',10000,true)$$,
  null,'invalid_bio','Bio control characters are rejected');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1401::smallint,'primary_courts',2020::smallint,array['other'],'تواصل عبر 01012345678',10000,true)$$,
  null,'contact_info_not_allowed','Phone contact information is rejected');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1401::smallint,'primary_courts',2020::smallint,array['other'],'visit example.com',10000,true)$$,
  null,'contact_info_not_allowed','Web contact information is rejected');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1401::smallint,'primary_courts',2020::smallint,array['other'],'',9999,true)$$,
  null,'invalid_rate','Rate below the minimum is rejected');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1401::smallint,'primary_courts',2020::smallint,array['other'],'',1000001,true)$$,
  null,'invalid_rate','Rate above the maximum is rejected');
select throws_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'BAR-3',1401::smallint,'primary_courts',2020::smallint,array['other'],'',10000,false)$$,
  null,'consent_required','Consent is required after all payload validation');
select is((select full_name from public.profiles where id='14000000-0000-4000-8000-000000000003'),null::text,
  'Failed registration rolls back without changing the profile');
select is((select count(*)::integer from public.user_roles where user_id='14000000-0000-4000-8000-000000000003'),0,
  'Failed registration creates no role');

select lives_ok(
  $$select public.register_legal_consultant('أحمد محمد محمود',1::smallint,'  bar-٣ / ca ',1401::smallint,'appeal_courts',2020::smallint,array['general_civil','other'],'خبرة في الاستشارات',25000,true)$$,
  'Valid consultant registration succeeds');
select is((select role from public.user_roles where user_id='14000000-0000-4000-8000-000000000003'),'legal_consultant',
  'Registration stores the legal consultant role');
select is((select bar_registration_number from public.consultant_profiles where user_id='14000000-0000-4000-8000-000000000003'),'BAR-3/CA',
  'Registration normalizes the bar number');
select is((select count(*)::integer from public.consultant_specialties where user_id='14000000-0000-4000-8000-000000000003'),2,
  'Registration stores one to five specialties');
select lives_ok(
  $$select rating_avg,rating_count,first_verified_at,is_listed,is_suspended
    from public.consultant_profiles$$,
  'Owner can read server-owned rating and listing columns');
select throws_ok(
  $$update public.consultant_profiles set is_listed=true
    where user_id='14000000-0000-4000-8000-000000000003'$$,
  '42501',null,'Owner cannot update consultant profile columns directly');
select throws_ok(
  $$delete from public.consultant_specialties
    where user_id='14000000-0000-4000-8000-000000000003'$$,
  '42501',null,'Owner cannot delete specialties directly');

set local "request.jwt.claims" to '{"sub":"14000000-0000-4000-8000-000000000004","role":"authenticated"}';
select is((select count(*)::integer from public.consultant_profiles),0,
  'Another authenticated user cannot read a consultant profile');
select throws_ok(
  $$insert into public.consultant_profiles(user_id,bar_registration_number,bar_branch_id,bar_grade,bar_first_registration_year,hourly_rate_piasters) values('14000000-0000-4000-8000-000000000004','DIRECT',1401,'primary_courts',2020,10000)$$,
  '42501',null,'Clients cannot insert consultant profiles directly');

set local "request.jwt.claims" to '{"sub":"14000000-0000-4000-8000-000000000003","role":"authenticated"}';
select lives_ok(
  $$select public.update_my_consultant_profile(array['employment_labor'],'Updated practice bio',1000000)$$,
  'Owner can update mutable consultant fields at any time');
select results_eq(
  $$select bio,hourly_rate_piasters from public.consultant_profiles where user_id='14000000-0000-4000-8000-000000000003'$$,
  $$values('Updated practice bio'::text,1000000::integer)$$,
  'Update changes bio and rate');
select results_eq(
  $$select specialty_code from public.consultant_specialties where user_id='14000000-0000-4000-8000-000000000003'$$,
  $$values('employment_labor'::text)$$,
  'Update replaces specialties');
select results_eq(
  $$select bar_registration_number,bar_branch_id,bar_grade,bar_first_registration_year
    from public.consultant_profiles where user_id='14000000-0000-4000-8000-000000000003'$$,
  $$values('BAR-3/CA'::text,1401::smallint,'appeal_courts'::text,2020::smallint)$$,
  'Update cannot change bar credential fields');
select throws_ok(
  $$select public.update_my_consultant_profile(array['other'],'01012345678',20000)$$,
  null,'contact_info_not_allowed','Update applies the contact detector');
select throws_ok(
  $$select public.update_my_consultant_profile(array['other'],'',9999)$$,
  null,'invalid_rate','Update applies rate bounds');
select is((select bio from public.consultant_profiles where user_id='14000000-0000-4000-8000-000000000003'),'Updated practice bio',
  'Failed update rolls back all mutable changes');

set local role postgres;
select throws_ok(
  $$insert into public.consultant_profiles(
      user_id,bar_registration_number,bar_branch_id,bar_grade,
      bar_first_registration_year,hourly_rate_piasters
    ) values(
      '14000000-0000-4000-8000-000000000010','FUTURE-YEAR',1401,
      'primary_courts',
      (extract(year from (now() at time zone 'Africa/Cairo'))::smallint+1)::smallint,
      20000
    )$$,
  null,'invalid_year','Table trigger enforces the current Cairo year');
insert into public.consultant_profiles(
  user_id,bar_registration_number,bar_branch_id,bar_grade,
  bar_first_registration_year,hourly_rate_piasters
) values(
  '14000000-0000-4000-8000-000000000004','NO-ROLE',1401,
  'primary_courts',2020,20000
);
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"14000000-0000-4000-8000-000000000004","role":"authenticated"}';
select throws_ok(
  $$select public.update_my_consultant_profile(array['other'],'',20000)$$,
  null,'wrong_role','Update requires legal consultant role membership');

set local role postgres;
insert into public.user_roles(user_id,role) values
  ('14000000-0000-4000-8000-000000000005','legal_consultant'),
  ('14000000-0000-4000-8000-000000000006','pharmacist');
select lives_ok(
  $$select private.grant_subscription('14000000-0000-4000-8000-000000000005','consultant_pro_month',now())$$,
  'Consultant plan can be granted to a legal consultant');
select throws_ok(
  $$select private.grant_subscription('14000000-0000-4000-8000-000000000006','consultant_pro_month',now())$$,
  null,'subscription_role_mismatch','Consultant plan rejects a non-consultant');
select is((select proposals_limit from public.subscriptions where user_id='14000000-0000-4000-8000-000000000005'),30,
  'Grant copies proposal quota into the subscription');
select is((select proposals_used from public.subscriptions where user_id='14000000-0000-4000-8000-000000000005'),0,
  'Granted subscription starts with zero proposals used');
select results_eq(
  $$select free_limit,free_window,free_window_days from private.consultant_proposal_constants()$$,
  $$values(3::integer,interval '7 days',7::integer)$$,
  'Free consultant baseline constants are centralized');

-- Regression: all three existing registration flows still work and retain the
-- one-role-per-account rule after expanding the user_roles constraint.
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"14000000-0000-4000-8000-000000000007","role":"authenticated"}';
select lives_ok(
  $$select public.register_practitioner('intern','محمود أحمد علي',1::smallint,1401::smallint,(extract(year from (now() at time zone 'Africa/Cairo'))::smallint+1)::smallint)$$,
  'Existing intern registration still works');
set local "request.jwt.claims" to '{"sub":"14000000-0000-4000-8000-000000000008","role":"authenticated"}';
select lives_ok(
  $$select public.register_practitioner('pharmacist','سارة أحمد علي',1::smallint,1401::smallint,2020::smallint)$$,
  'Existing pharmacist registration still works');
set local "request.jwt.claims" to '{"sub":"14000000-0000-4000-8000-000000000009","role":"authenticated"}';
select lives_ok(
  $$select public.register_pharmacy_owner('خالد أحمد علي','صيدلية اختبار 14','محمود أحمد علي','سامي أحمد علي','PH-14',1::smallint,'عنوان اختبار تفصيلي رقم 14')$$,
  'Existing pharmacy owner registration still works');
select throws_ok(
  $$select public.register_legal_consultant('خالد أحمد علي',1::smallint,'BAR-9',1401::smallint,'primary_courts',2020::smallint,array['other'],'',10000,true)$$,
  null,'already_registered','Existing owner cannot add consultant as a second role');

set local role postgres;
select lives_ok(
  $$select private.grant_subscription('14000000-0000-4000-8000-000000000008','basic_week',now())$$,
  'Existing practitioner plan grants still work for pharmacists');
select lives_ok(
  $$select private.grant_subscription('14000000-0000-4000-8000-000000000009','owner_plus_month',now())$$,
  'Existing owner plan grants still work for pharmacy owners');

select like(
  pg_get_functiondef('private.register_legal_consultant(text,smallint,text,smallint,text,smallint,text[],text,integer,boolean)'::regprocedure),
  '%from public.profiles%for update%public.user_roles%',
  'Registration locks the profile before checking roles');
select like(
  pg_get_functiondef('private.update_my_consultant_profile(text[],text,integer)'::regprocedure),
  '%from public.profiles%for update%from public.consultant_profiles%for update%',
  'Update uses profile then consultant-profile lock order');

select * from finish();
rollback;
