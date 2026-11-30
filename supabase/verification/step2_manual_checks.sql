-- Manual Verification Script for Step 2 Migrations
-- Paste these queries into the Supabase SQL Editor (dev project) to verify schema, RLS, and security rules.
-- Run in a single transaction or section by section.

--------------------------------------------------------------------------------
-- 1. Verify RLS is enabled on all tables
-- Expected: rowsecurity = true for all 5 tables (admin_users, governorates, universities, syndicate_branches, profiles, user_roles)
--------------------------------------------------------------------------------
select tablename, rowsecurity
from pg_tables
where schemaname = 'public'
  and tablename in (
    'admin_users',
    'governorates',
    'universities',
    'syndicate_branches',
    'profiles',
    'user_roles'
  );

--------------------------------------------------------------------------------
-- 2. Verify table-level and column-level privileges
-- Expected:
-- - admin_users: NO grants to anon or authenticated.
-- - governorates, universities, syndicate_branches: SELECT only to anon and authenticated.
-- - profiles: SELECT and UPDATE only to authenticated (no insert, delete, and restricted columns).
-- - user_roles: SELECT only to authenticated (no insert, update, delete).
--------------------------------------------------------------------------------
select table_name, grantee, privilege_type
from information_schema.table_privileges
where table_schema = 'public'
  and grantee in ('anon', 'authenticated')
  and table_name in ('admin_users', 'governorates', 'universities', 'syndicate_branches', 'profiles', 'user_roles')
order by table_name, grantee, privilege_type;

select table_name, column_name, grantee, privilege_type
from information_schema.column_privileges
where table_schema = 'public'
  and grantee in ('anon', 'authenticated')
  and table_name = 'profiles'
order by table_name, grantee, column_name, privilege_type;

--------------------------------------------------------------------------------
-- 3. Verify RLS Policies
-- Expected:
-- - admin_users: 0 policies (locked out completely from client roles).
-- - governorates: governorates_select_active (SELECT, {anon, authenticated}).
-- - universities: universities_select_active (SELECT, {anon, authenticated}).
-- - syndicate_branches: syndicate_branches_select_active (SELECT, {anon, authenticated}).
-- - profiles: profiles_select_own (SELECT, {authenticated}), profiles_update_own (UPDATE, {authenticated}).
-- - user_roles: user_roles_select_own (SELECT, {authenticated}).
--------------------------------------------------------------------------------
select tablename, policyname, roles, cmd, qual, with_check
from pg_policies
where schemaname = 'public'
  and tablename in ('admin_users', 'governorates', 'universities', 'syndicate_branches', 'profiles', 'user_roles')
order by tablename, policyname;

--------------------------------------------------------------------------------
-- 4. Functional Simulation (wrapped in BEGIN / ROLLBACK to avoid modifying data)
--------------------------------------------------------------------------------
begin;

-- A. Test as anon:
-- Expected: Can read governorates (returns 27 rows).
-- Cannot insert into governorates (permission denied error).
set local role anon;

select count(*) as active_governorates_count from public.governorates;
-- Expected: 27

-- B. Test as authenticated user:
-- Create a test user context
set local role authenticated;
set local "request.jwt.claims" to '{"sub": "a0000000-0000-0000-0000-000000000001", "role": "authenticated", "aal": "aal1"}';

-- Add a claimed role via public RPC
-- Expected: Returns void without errors
select public.add_my_role('pharmacist');

-- Check claimed role visibility
-- Expected: 1 row with role = 'pharmacist'
select * from public.user_roles;

-- Remove claimed role via public RPC
-- Expected: Returns void without errors
select public.remove_my_role('pharmacist');

-- Verify role is removed
-- Expected: 0 rows
select * from public.user_roles;

-- Verify admin check returns false for non-admin
-- Expected: false
select private.is_verification_admin();

rollback;
