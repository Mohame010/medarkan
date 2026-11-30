-- pgTAP Test Suite for Step 2 Migrations
-- Execution: supabase test db

begin;

select plan(24);

-- Test 1: Verify private schema exists and is not accessible to anon
select has_schema('private', 'Schema private should exist');

-- Setup test fixtures (runs as superuser / postgres before switching roles)
insert into auth.users (id, email)
values
  ('11111111-1111-1111-1111-111111111111', 'user1@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'user2@example.com'),
  ('99999999-9999-9999-9999-999999999999', 'admin@example.com')
on conflict (id) do nothing;

insert into public.admin_users (user_id)
values ('99999999-9999-9999-9999-999999999999')
on conflict (user_id) do nothing;

-- Test 2: Verify signup trigger auto-created profile for user1
select results_eq(
  $$ select count(*)::integer from public.profiles where id = '11111111-1111-1111-1111-111111111111' $$,
  $$ values (1::integer) $$,
  'Signup trigger should auto-create profile row'
);

-- Test 3 & 4: admin_users table is inaccessible to clients
set local role anon;
select throws_ok(
  $$ select count(*) from public.admin_users $$,
  '42501',
  null,
  'Anon must not read admin_users'
);

set local role authenticated;
set local "request.jwt.claims" to '{"sub": "11111111-1111-1111-1111-111111111111", "role": "authenticated"}';
select throws_ok(
  $$ select count(*) from public.admin_users $$,
  '42501',
  null,
  'Authenticated users must not read admin_users directly'
);

-- Test 5, 6, 7: is_verification_admin logic
-- Case A: Normal user (not admin)
set local role authenticated;
set local "request.jwt.claims" to '{"sub": "11111111-1111-1111-1111-111111111111", "role": "authenticated", "aal": "aal2"}';
select is(
  private.is_verification_admin(),
  false,
  'Non-admin user should return false even with aal2'
);

-- Case B: Admin user without aal2
set local role authenticated;
set local "request.jwt.claims" to '{"sub": "99999999-9999-9999-9999-999999999999", "role": "authenticated", "aal": "aal1"}';
select is(
  private.is_verification_admin(),
  false,
  'Admin user without aal2 should return false'
);

-- Case C: Admin user with aal2
set local role authenticated;
set local "request.jwt.claims" to '{"sub": "99999999-9999-9999-9999-999999999999", "role": "authenticated", "aal": "aal2"}';
select is(
  private.is_verification_admin(),
  true,
  'Admin user with aal2 should return true'
);

-- Test 8, 9, 10: Lookup tables read/write controls
set local role anon;
select lives_ok(
  $$ select count(*) from public.governorates $$,
  'Anon can read active governorates'
);

select throws_ok(
  $$ insert into public.governorates (name_ar, name_en) values ('اختبار', 'Test Gov') $$,
  '42501',
  null,
  'Anon cannot insert into governorates'
);

set local role authenticated;
set local "request.jwt.claims" to '{"sub": "11111111-1111-1111-1111-111111111111", "role": "authenticated"}';
select throws_ok(
  $$ delete from public.governorates where name_en = 'Cairo' $$,
  '42501',
  null,
  'Authenticated users cannot delete from governorates'
);

-- Test 11, 12, 13: Profiles table access
-- Anon cannot read profiles
set local role anon;
select throws_ok(
  $$ select count(*) from public.profiles $$,
  '42501',
  null,
  'Anon cannot select profiles'
);

-- Authenticated User 1 can view own profile
set local role authenticated;
set local "request.jwt.claims" to '{"sub": "11111111-1111-1111-1111-111111111111", "role": "authenticated"}';
select results_eq(
  $$ select count(*)::integer from public.profiles where id = '11111111-1111-1111-1111-111111111111' $$,
  $$ values (1::integer) $$,
  'Authenticated user can view own profile'
);

-- Authenticated User 1 cannot view User 2's profile
select results_eq(
  $$ select count(*)::integer from public.profiles where id = '22222222-2222-2222-2222-222222222222' $$,
  $$ values (0::integer) $$,
  'User 1 cannot view User 2 profile'
);

-- Test 14, 15: Column-level permissions on profiles
-- User 1 can update full_name
select lives_ok(
  $$ update public.profiles set full_name = 'Dr. Ahmed' where id = '11111111-1111-1111-1111-111111111111' $$,
  'User 1 can update full_name on own profile'
);

-- User 1 cannot update created_at (grant restricted)
select throws_ok(
  $$ update public.profiles set created_at = now() where id = '11111111-1111-1111-1111-111111111111' $$,
  '42501',
  null,
  'User 1 cannot update created_at'
);

-- Test 16, 17: Direct user_roles write protection
select throws_ok(
  $$ insert into public.user_roles (user_id, role) values ('11111111-1111-1111-1111-111111111111', 'pharmacist') $$,
  '42501',
  null,
  'Direct insert into user_roles is denied'
);

select throws_ok(
  $$ delete from public.user_roles where user_id = '11111111-1111-1111-1111-111111111111' $$,
  '42501',
  null,
  'Direct delete from user_roles is denied'
);

-- Test 18, 19, 20: RPC add_my_role
-- Add valid role via public RPC
select lives_ok(
  $$ select public.add_my_role('pharmacist') $$,
  'User can add a valid role via RPC'
);

-- Check role was added
select results_eq(
  $$ select role from public.user_roles where user_id = '11111111-1111-1111-1111-111111111111' $$,
  $$ values ('pharmacist'::text) $$,
  'User role pharmacist exists'
);

-- Invalid role should throw exception
select throws_ok(
  $$ select public.add_my_role('doctor') $$,
  null,
  'invalid role: doctor',
  'Adding invalid role throws exception'
);

-- Test 21: User 2 cannot see User 1's role
set local role authenticated;
set local "request.jwt.claims" to '{"sub": "22222222-2222-2222-2222-222222222222", "role": "authenticated"}';
select results_eq(
  $$ select count(*)::integer from public.user_roles where user_id = '11111111-1111-1111-1111-111111111111' $$,
  $$ values (0::integer) $$,
  'User 2 cannot view User 1 roles'
);

-- Test 22: User 2 adds role, does not affect User 1
select lives_ok(
  $$ select public.add_my_role('intern') $$,
  'User 2 can add role intern via RPC'
);

-- Test 23, 24: RPC remove_my_role
set local role authenticated;
set local "request.jwt.claims" to '{"sub": "11111111-1111-1111-1111-111111111111", "role": "authenticated"}';
select lives_ok(
  $$ select public.remove_my_role('pharmacist') $$,
  'User 1 can remove role via RPC'
);

select results_eq(
  $$ select count(*)::integer from public.user_roles where user_id = '11111111-1111-1111-1111-111111111111' $$,
  $$ values (0::integer) $$,
  'User 1 has no roles after removal'
);

rollback;

-- Tests 25-28: Migration 20261017000005 - revoke role RPCs from authenticated
-- Authenticated must not be able to call add_my_role or remove_my_role
-- (public or private) after the revoke migration is applied.

begin;

select plan(4);

set local role authenticated;
set local "request.jwt.claims" to '{"sub": "11111111-1111-1111-1111-111111111111", "role": "authenticated"}';

-- Test 25: authenticated cannot call public.add_my_role
select throws_ok(
  $$ select public.add_my_role('pharmacist') $$,
  '42501',
  null,
  'authenticated cannot execute public.add_my_role after revocation'
);

-- Test 26: authenticated cannot call public.remove_my_role
select throws_ok(
  $$ select public.remove_my_role('pharmacist') $$,
  '42501',
  null,
  'authenticated cannot execute public.remove_my_role after revocation'
);

-- Test 27: authenticated cannot call private.add_my_role directly
select throws_ok(
  $$ select private.add_my_role('pharmacist') $$,
  '42501',
  null,
  'authenticated cannot execute private.add_my_role after revocation'
);

-- Test 28: authenticated cannot call private.remove_my_role directly
select throws_ok(
  $$ select private.remove_my_role('pharmacist') $$,
  '42501',
  null,
  'authenticated cannot execute private.remove_my_role after revocation'
);

rollback;
