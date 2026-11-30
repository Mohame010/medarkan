-- pgTAP Test Suite for Step 4a Migrations
-- Execution: supabase test db

begin;

select plan(42);

-- 1. Verify schema elements exist
select has_column('public', 'profiles', 'verification_status', 'profiles must contain verification_status');
select has_table('public', 'practitioner_details', 'practitioner_details table must exist');
select has_table('public', 'pharmacies', 'pharmacies table must exist');

-- Setup test fixtures (runs as postgres role)
insert into auth.users (id, email)
values
  ('11111111-1111-1111-1111-111111111111', 'user1@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'user2@example.com'),
  ('33333333-3333-3333-3333-333333333333', 'user3@example.com'),
  ('44444444-4444-4444-4444-444444444444', 'user4@example.com'),
  ('55555555-5555-5555-5555-555555555555', 'user5@example.com')
on conflict (id) do nothing;

-- Ensure test university exists
insert into public.universities (id, name_ar, name_en, governorate_id, is_active)
overriding system value
values (101, 'جامعة القاهرة التجريبية', 'Cairo Test University', 1, true)
on conflict (id) do nothing;

-- 2-5: Anon permissions denied
set local role anon;

select throws_ok(
  $$ select count(*) from public.practitioner_details $$,
  '42501',
  null,
  'Anon must not read practitioner_details'
);

select throws_ok(
  $$ select count(*) from public.pharmacies $$,
  '42501',
  null,
  'Anon must not read pharmacies'
);

select throws_ok(
  $$ select public.register_practitioner('intern', 'د. أحمد محمد علي', 1::smallint, 101::smallint, 2026::smallint) $$,
  '42501',
  null,
  'Anon must not execute register_practitioner'
);

select throws_ok(
  $$ select public.register_pharmacy_owner('د. أحمد محمد علي', 'صيدلية النور', 'د. مصطفى محمود سالم', 'د. هاني حسن علي', 'LIC-1001', 1::smallint, 'شارع التحرير مبنى 5 الدقي') $$,
  '42501',
  null,
  'Anon must not execute register_pharmacy_owner'
);

-- 6-12: Authenticated clients cannot perform direct writes or alter verification_status
set local role authenticated;
set local "request.jwt.claims" to '{"sub": "11111111-1111-1111-1111-111111111111", "role": "authenticated"}';

select throws_ok(
  $$ insert into public.practitioner_details (user_id, university_id, graduation_year) values ('11111111-1111-1111-1111-111111111111', 101, 2025) $$,
  '42501',
  null,
  'Authenticated client direct insert on practitioner_details denied'
);

select throws_ok(
  $$ update public.practitioner_details set graduation_year = 2026 where user_id = '11111111-1111-1111-1111-111111111111' $$,
  '42501',
  null,
  'Authenticated client direct update on practitioner_details denied'
);

select throws_ok(
  $$ delete from public.practitioner_details where user_id = '11111111-1111-1111-1111-111111111111' $$,
  '42501',
  null,
  'Authenticated client direct delete on practitioner_details denied'
);

select throws_ok(
  $$ insert into public.pharmacies (owner_id, name, license_holder_name, manager_name, license_number, governorate_id, address) values ('11111111-1111-1111-1111-111111111111', 'صيدلية', 'حامل رخصة تجريبي', 'مدير تجريبي', 'LIC-1', 1, 'عنوان تجريبي تفصيلي') $$,
  '42501',
  null,
  'Authenticated client direct insert on pharmacies denied'
);

select throws_ok(
  $$ update public.pharmacies set name = 'صيدلية أخرى' where owner_id = '11111111-1111-1111-1111-111111111111' $$,
  '42501',
  null,
  'Authenticated client direct update on pharmacies denied'
);

select throws_ok(
  $$ delete from public.pharmacies where owner_id = '11111111-1111-1111-1111-111111111111' $$,
  '42501',
  null,
  'Authenticated client direct delete on pharmacies denied'
);

select throws_ok(
  $$ update public.profiles set verification_status = 'verified' where id = '11111111-1111-1111-1111-111111111111' $$,
  '42501',
  null,
  'Client direct update on profiles.verification_status denied'
);

-- 13-17: register_practitioner happy path (intern) and idempotency check
-- User 1 registers as intern
select lives_ok(
  $$ select public.register_practitioner('intern', 'أحمد محمود السيد', 1::smallint, 101::smallint, (extract(year from (now() at time zone 'Africa/Cairo'))::smallint + 1)::smallint) $$,
  'User 1 can register as intern via RPC'
);

select results_eq(
  $$ select full_name from public.profiles where id = '11111111-1111-1111-1111-111111111111' $$,
  $$ values ('أحمد محمود السيد'::text) $$,
  'RPC sets full_name on profiles while status is unverified'
);

select results_eq(
  $$ select count(*)::integer from public.practitioner_details where user_id = '11111111-1111-1111-1111-111111111111' $$,
  $$ values (1::integer) $$,
  'RPC creates practitioner_details record'
);

select results_eq(
  $$ select role from public.user_roles where user_id = '11111111-1111-1111-1111-111111111111' $$,
  $$ values ('intern'::text) $$,
  'RPC creates user_roles record with role intern'
);

select throws_ok(
  $$ select public.register_practitioner('intern', 'أحمد محمود السيد', 1::smallint, 101::smallint, 2026::smallint) $$,
  null,
  'already_registered',
  'Second registration call raises already_registered'
);

-- 18-25: Validation rules on register_practitioner (User 4)
set local "request.jwt.claims" to '{"sub": "44444444-4444-4444-4444-444444444444", "role": "authenticated"}';

select throws_ok(
  $$ select public.register_practitioner('doctor', 'أحمد محمود السيد', 1::smallint, 101::smallint, 2026::smallint) $$,
  null,
  'invalid_role',
  'RPC rejects invalid role'
);

select throws_ok(
  $$ select public.register_practitioner('pharmacist', 'أحمد محمود', 1::smallint, 101::smallint, 2020::smallint) $$,
  null,
  'invalid_name',
  'RPC rejects personal name with fewer than 3 words'
);

select throws_ok(
  $$ select public.register_practitioner('pharmacist', 'أحمد 123 محمود', 1::smallint, 101::smallint, 2020::smallint) $$,
  null,
  'invalid_name',
  'RPC rejects personal name containing digits'
);

select throws_ok(
  $$ select public.register_practitioner('pharmacist', 'أحمد محمود السيد', 999::smallint, 101::smallint, 2020::smallint) $$,
  null,
  'unknown_reference',
  'RPC rejects non-existent governorate_id'
);

select throws_ok(
  $$ select public.register_practitioner('pharmacist', 'أحمد محمود السيد', 1::smallint, 999::smallint, 2020::smallint) $$,
  null,
  'unknown_reference',
  'RPC rejects non-existent university_id'
);

select throws_ok(
  $$ select public.register_practitioner('intern', 'أحمد محمود السيد', 1::smallint, 101::smallint, 2010::smallint) $$,
  null,
  'invalid_year',
  'RPC rejects intern graduation year older than Cairo current year - 1'
);

select throws_ok(
  $$ select public.register_practitioner('pharmacist', 'أحمد محمود السيد', 1::smallint, 101::smallint, 2090::smallint) $$,
  null,
  'invalid_year',
  'RPC rejects pharmacist graduation year in the future'
);

select throws_ok(
  $$ select public.register_practitioner('pharmacist', 'أحمد محمود السيد', 1::smallint, 101::smallint, 1950::smallint) $$,
  null,
  'invalid_year',
  'RPC rejects pharmacist graduation year before 1960'
);

-- 26: register_practitioner happy path (pharmacist) - User 2
set local "request.jwt.claims" to '{"sub": "22222222-2222-2222-2222-222222222222", "role": "authenticated"}';
select lives_ok(
  $$ select public.register_practitioner('pharmacist', 'سارة كمال عثمان', 1::smallint, 101::smallint, 2020::smallint) $$,
  'User 2 can register as pharmacist via RPC'
);

-- 27-33: register_pharmacy_owner happy path & validation - User 3
set local "request.jwt.claims" to '{"sub": "33333333-3333-3333-3333-333333333333", "role": "authenticated"}';

select lives_ok(
  $$ select public.register_pharmacy_owner('محمد إبراهيم حسنين', 'صيدلية الأمل الحديثة', 'عادل فوزي محمود', 'خالد نبيل مصطفى', 'LIC-5501/CA', 1::smallint, 'شارع القصر العيني رقم 24 القاهرة') $$,
  'User 3 can register pharmacy owner via RPC'
);

select results_eq(
  $$ select count(*)::integer from public.pharmacies where owner_id = '33333333-3333-3333-3333-333333333333' $$,
  $$ values (1::integer) $$,
  'RPC creates pharmacy record'
);

select results_eq(
  $$ select role from public.user_roles where user_id = '33333333-3333-3333-3333-333333333333' $$,
  $$ values ('pharmacy_owner'::text) $$,
  'RPC creates user_roles record with role pharmacy_owner'
);

select throws_ok(
  $$ select public.register_pharmacy_owner('محمد إبراهيم حسنين', 'صيدلية ثانية', 'عادل فوزي محمود', 'خالد نبيل مصطفى', 'LIC-5502', 1::smallint, 'شارع القصر العيني') $$,
  null,
  'already_registered',
  'Second registration call raises already_registered for pharmacy owner'
);

-- Validation checks for pharmacy registration (User 4)
set local "request.jwt.claims" to '{"sub": "44444444-4444-4444-4444-444444444444", "role": "authenticated"}';

select throws_ok(
  $$ select public.register_pharmacy_owner('محمد إبراهيم حسنين', 'صيدلية الأمل', 'عادل فوزي محمود', 'خالد مدير', 'LIC-5501', 1::smallint, 'شارع التحرير رقم 15') $$,
  null,
  'invalid_name',
  'Pharmacy owner rejects manager name with fewer than 3 words'
);

select throws_ok(
  $$ select public.register_pharmacy_owner('محمد إبراهيم حسنين', 'صيدلية الأمل', 'عادل فوزي محمود', 'خالد نبيل مصطفى', 'LIC@5501', 1::smallint, 'شارع التحرير رقم 15') $$,
  null,
  'invalid_license',
  'Pharmacy owner rejects license number with forbidden symbol'
);

select throws_ok(
  $$ select public.register_pharmacy_owner('محمد إبراهيم حسنين', 'صيدلية الأمل', 'عادل فوزي محمود', 'خالد نبيل مصطفى', 'LIC-5501', 1::smallint, 'قصير') $$,
  null,
  'invalid_address',
  'Pharmacy owner rejects address shorter than 10 characters'
);

-- 34-35: RLS row isolation between users
set local "request.jwt.claims" to '{"sub": "11111111-1111-1111-1111-111111111111", "role": "authenticated"}';
select results_eq(
  $$ select count(*)::integer from public.pharmacies where owner_id = '33333333-3333-3333-3333-333333333333' $$,
  $$ values (0::integer) $$,
  'User 1 cannot see User 3 pharmacies'
);

set local "request.jwt.claims" to '{"sub": "33333333-3333-3333-3333-333333333333", "role": "authenticated"}';
select results_eq(
  $$ select count(*)::integer from public.practitioner_details where user_id = '11111111-1111-1111-1111-111111111111' $$,
  $$ values (0::integer) $$,
  'User 3 cannot see User 1 practitioner details'
);

-- 36-37: Partial unique index behavior on pharmacies
-- User 5 registers a second claim with the same license_number and governorate_id as User 3
set local "request.jwt.claims" to '{"sub": "55555555-5555-5555-5555-555555555555", "role": "authenticated"}';
select lives_ok(
  $$ select public.register_pharmacy_owner('سامح كمال طاهر', 'صيدلية الأمل فرع 2', 'عادل فوزي محمود', 'شريف مدحت سالم', 'LIC-5501/CA', 1::smallint, 'شارع القصر العيني رقم 26 القاهرة') $$,
  'Two unverified claims with identical license and governorate are permitted'
);

-- As postgres, promoting both unverified claims to verified must violate partial unique index
set local role postgres;
update public.pharmacies set status = 'verified' where owner_id = '33333333-3333-3333-3333-333333333333';
select throws_ok(
  $$ update public.pharmacies set status = 'verified' where owner_id = '55555555-5555-5555-5555-555555555555' $$,
  '23505',
  null,
  'Promoting a second claim to verified with duplicate license in same governorate violates partial unique index'
);

-- 38-41: Profile full_name lock trigger tests
-- A. Update allowed when status is unverified (User 4)
set local role authenticated;
set local "request.jwt.claims" to '{"sub": "44444444-4444-4444-4444-444444444444", "role": "authenticated"}';
select lives_ok(
  $$ update public.profiles set full_name = 'طارق محمود سامي' where id = '44444444-4444-4444-4444-444444444444' $$,
  'Client update of full_name allowed when verification_status is unverified'
);

-- B. Client update blocked when status is pending
set local role postgres;
update public.profiles set verification_status = 'pending' where id = '44444444-4444-4444-4444-444444444444';

set local role authenticated;
set local "request.jwt.claims" to '{"sub": "44444444-4444-4444-4444-444444444444", "role": "authenticated"}';
select throws_ok(
  $$ update public.profiles set full_name = 'اسم جديد مرفوض' where id = '44444444-4444-4444-4444-444444444444' $$,
  null,
  'name_locked_under_verification',
  'Client update of full_name blocked when verification_status is pending'
);

-- C. Client update blocked when status is verified
set local role postgres;
update public.profiles set verification_status = 'verified' where id = '44444444-4444-4444-4444-444444444444';

set local role authenticated;
set local "request.jwt.claims" to '{"sub": "44444444-4444-4444-4444-444444444444", "role": "authenticated"}';
select throws_ok(
  $$ update public.profiles set full_name = 'اسم جديد مرفوض آخر' where id = '44444444-4444-4444-4444-444444444444' $$,
  null,
  'name_locked_under_verification',
  'Client update of full_name blocked when verification_status is verified'
);

-- D. Postgres role update succeeds even when status is verified
set local role postgres;
select lives_ok(
  $$ update public.profiles set full_name = 'اسم معدل بواسطة المشرف' where id = '44444444-4444-4444-4444-444444444444' $$,
  'Postgres role update of full_name succeeds when verification_status is verified'
);

-- 42: Concurrency check: RPC called when caller profile is missing raises profile_missing
-- Create auth user without profile row (simulating profile deletion or missing trigger)
insert into auth.users (id, email)
values ('66666666-6666-6666-6666-666666666666', 'user6@example.com')
on conflict (id) do nothing;
delete from public.profiles where id = '66666666-6666-6666-6666-666666666666';

set local role authenticated;
set local "request.jwt.claims" to '{"sub": "66666666-6666-6666-6666-666666666666", "role": "authenticated"}';
select throws_ok(
  $$ select public.register_practitioner('pharmacist', 'أحمد محمود السيد', 1::smallint, 101::smallint, 2020::smallint) $$,
  null,
  'profile_missing',
  'RPC raises profile_missing if user has no profile row'
);

rollback;
