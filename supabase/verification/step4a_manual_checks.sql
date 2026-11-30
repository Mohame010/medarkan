-- Manual Verification Script for Step 4a Migrations
-- Paste these queries into the Supabase SQL Editor (dev project) to verify schema, RLS, grants, and registration RPCs.
-- Run in a single transaction or section by section.

--------------------------------------------------------------------------------
-- 1. Verify RLS is enabled on all affected tables
-- Expected: rowsecurity = true for practitioner_details, pharmacies, profiles
--------------------------------------------------------------------------------
select tablename, rowsecurity
from pg_tables
where schemaname = 'public'
  and tablename in ('practitioner_details', 'pharmacies', 'profiles');

--------------------------------------------------------------------------------
-- 2. Verify table-level and column-level privileges
-- Expected:
-- - practitioner_details: SELECT only for authenticated; NO grants for anon
-- - pharmacies: SELECT only for authenticated; NO grants for anon
-- - profiles: SELECT includes verification_status for authenticated; UPDATE does NOT include verification_status
--------------------------------------------------------------------------------
select table_name, grantee, privilege_type
from information_schema.table_privileges
where table_schema = 'public'
  and grantee in ('anon', 'authenticated')
  and table_name in ('practitioner_details', 'pharmacies')
order by table_name, grantee, privilege_type;

select table_name, column_name, grantee, privilege_type
from information_schema.column_privileges
where table_schema = 'public'
  and grantee in ('anon', 'authenticated')
  and table_name = 'profiles'
  and column_name = 'verification_status'
order by grantee, privilege_type;

--------------------------------------------------------------------------------
-- 3. Verify RLS Policies
-- Expected:
-- - practitioner_details: practitioner_details_select_own (SELECT, authenticated)
-- - pharmacies: pharmacies_select_own (SELECT, authenticated)
--------------------------------------------------------------------------------
select tablename, policyname, roles, cmd, qual
from pg_policies
where schemaname = 'public'
  and tablename in ('practitioner_details', 'pharmacies')
order by tablename, policyname;

--------------------------------------------------------------------------------
-- 4. Verify Indexes (including partial unique index on pharmacies)
-- Expected:
-- - idx_pharmacies_verified_license_unique exists with indisunique = true and indpred containing (status = 'verified'::text)
--------------------------------------------------------------------------------
select
  i.relname as index_name,
  t.relname as table_name,
  ix.indisunique as is_unique,
  pg_get_expr(ix.indpred, ix.indrelid) as partial_predicate
from pg_index ix
join pg_class i on i.oid = ix.indexrelid
join pg_class t on t.oid = ix.indrelid
where t.relname in ('practitioner_details', 'pharmacies')
order by index_name;

--------------------------------------------------------------------------------
-- 5. Functional Simulation (wrapped in BEGIN / ROLLBACK to avoid mutating data)
--------------------------------------------------------------------------------
begin;

-- A. Test as anon:
-- Expected: Permission denied (error 42501) on reading practitioner_details or pharmacies
set local role anon;

-- This statement should fail if uncommented:
-- select * from public.practitioner_details;

-- B. Test as authenticated user:
-- Create test profile and context
set local role postgres;
insert into auth.users (id, email)
values ('b0000000-0000-0000-0000-000000000001', 'sim_user@example.com')
on conflict (id) do nothing;

insert into public.universities (id, name_ar, name_en, governorate_id, is_active)
overriding system value
values (201, 'جامعة حلوان التجريبية', 'Helwan Test University', 1, true)
on conflict (id) do nothing;

set local role authenticated;
set local "request.jwt.claims" to '{"sub": "b0000000-0000-0000-0000-000000000001", "role": "authenticated"}';

-- Test 1: Register practitioner (pharmacist)
-- Expected: returns void without error
select public.register_practitioner(
  'pharmacist',
  'د. طارق محمود السيد',
  1::smallint,
  201::smallint,
  2020::smallint
);

-- Test 2: Verify data insertion
-- Expected: 1 row in profiles with full_name 'د. طارق محمود السيد', 1 row in practitioner_details, 1 row in user_roles
select full_name, governorate_id, verification_status
from public.profiles
where id = 'b0000000-0000-0000-0000-000000000001';

select *
from public.practitioner_details
where user_id = 'b0000000-0000-0000-0000-000000000001';

select *
from public.user_roles
where user_id = 'b0000000-0000-0000-0000-000000000001';

-- Test 3: Idempotency check - calling again should raise 'already_registered'
-- Expected: Exception with message 'already_registered'
-- select public.register_practitioner('pharmacist', 'د. طارق محمود السيد', 1::smallint, 201::smallint, 2020::smallint);

-- Test 4: Profile full_name lock trigger
-- A. Update when unverified: should succeed
update public.profiles
set full_name = 'د. طارق محمود حسنين'
where id = 'b0000000-0000-0000-0000-000000000001';
-- Expected: 1 row updated

-- B. Update when pending or verified as client: should raise 'name_locked_under_verification'
set local role postgres;
update public.profiles
set verification_status = 'pending'
where id = 'b0000000-0000-0000-0000-000000000001';

set local role authenticated;
set local "request.jwt.claims" to '{"sub": "b0000000-0000-0000-0000-000000000001", "role": "authenticated"}';

-- This statement should fail with 'name_locked_under_verification' if uncommented:
-- update public.profiles set full_name = 'اسم جديد مرفوض' where id = 'b0000000-0000-0000-0000-000000000001';

-- C. Update as postgres role when verified: should succeed
set local role postgres;
update public.profiles
set verification_status = 'verified'
where id = 'b0000000-0000-0000-0000-000000000001';

update public.profiles
set full_name = 'د. طارق محمود المعتمد'
where id = 'b0000000-0000-0000-0000-000000000001';
-- Expected: 1 row updated

rollback;
