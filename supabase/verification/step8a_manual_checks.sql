-- Step 8a manual checks for the development SQL Editor.
-- Do not run against production. Read each expected result before executing.

-- PRE-APPLY CHECK 1. Run this query before applying the Step 8a migrations.
-- Expected: either no rows, meaning PostGIS is not installed, or exactly one
-- row with extension_schema = 'extensions'. If another schema is reported,
-- stop. Migration 20261017000006 will fail with a clear message and will not
-- attempt to move or recreate the existing extension.
select e.extname, n.nspname as extension_schema, e.extversion
from pg_catalog.pg_extension e
join pg_catalog.pg_namespace n on n.oid = e.extnamespace
where e.extname = 'postgis';

-- PRE-APPLY CHECK 2. Capture the actual authenticated pharmacy column grants.
-- Expected before Step 8a: the existing columns id, owner_id, name,
-- license_holder_name, manager_name, license_number, governorate_id, address,
-- status, created_at, and updated_at are reported. Save this result and compare
-- it with the post-apply query below.
select cp.column_name, cp.privilege_type
from information_schema.column_privileges cp
where cp.table_schema = 'public' and cp.table_name = 'pharmacies'
  and cp.grantee = 'authenticated'
order by cp.column_name, cp.privilege_type;

-- POST-APPLY CHECK 1.
-- Expected: PostGIS is installed in extensions and the geography column and
-- generated location_set column exist.
select c.column_name, c.data_type, c.udt_schema, c.udt_name,
  c.is_generated, c.generation_expression
from information_schema.columns c
where c.table_schema = 'public' and c.table_name = 'pharmacies'
  and c.column_name in ('location','location_set')
order by c.column_name;

-- POST-APPLY CHECK 2.
-- Expected: the saved pre-apply pharmacy column list is unchanged and has one
-- addition, location_set. The location column must not appear.
select cp.column_name, cp.privilege_type
from information_schema.column_privileges cp
where cp.table_schema = 'public' and cp.table_name = 'pharmacies'
  and cp.grantee = 'authenticated'
order by cp.column_name, cp.privilege_type;

-- Expected: idx_pharmacies_location uses GiST; the jobs indexes include the
-- descending partial keyset index, owner/created index, FK indexes, and partial
-- open-pharmacy index.
select schemaname, tablename, indexname, indexdef
from pg_catalog.pg_indexes
where schemaname = 'public'
  and tablename in ('pharmacies','jobs')
  and indexname in (
    'idx_pharmacies_location','idx_jobs_open_keyset',
    'idx_jobs_governorate_id','idx_jobs_pharmacy_id',
    'idx_jobs_owner_created_at','idx_jobs_open_pharmacy'
  )
order by tablename,indexname;

-- Expected: jobs has RLS enabled and exactly one client policy,
-- jobs_select_own, for authenticated SELECT.
select c.relname, c.relrowsecurity, p.policyname, p.roles, p.cmd,
  p.qual, p.with_check
from pg_catalog.pg_class c
join pg_catalog.pg_namespace n on n.oid = c.relnamespace
left join pg_catalog.pg_policies p
  on p.schemaname = n.nspname and p.tablename = c.relname
where n.nspname = 'public' and c.relname = 'jobs';

-- Expected: authenticated has SELECT only on jobs. No INSERT, UPDATE, DELETE,
-- TRUNCATE, TRIGGER, or REFERENCES privilege is true for anon/authenticated.
select r.rolname,
  has_table_privilege(r.rolname,'public.jobs','select') as can_select,
  has_table_privilege(r.rolname,'public.jobs','insert') as can_insert,
  has_table_privilege(r.rolname,'public.jobs','update') as can_update,
  has_table_privilege(r.rolname,'public.jobs','delete') as can_delete
from pg_catalog.pg_roles r
where r.rolname in ('anon','authenticated')
order by r.rolname;

-- Expected: all public wrappers are SECURITY INVOKER; private implementations
-- are SECURITY DEFINER; search_jobs and get_job_details are STABLE; every
-- function has an empty proconfig search_path entry.
select n.nspname, p.proname, p.prosecdef, p.provolatile, p.proconfig,
  pg_catalog.pg_get_function_identity_arguments(p.oid) as identity_arguments
from pg_catalog.pg_proc p
join pg_catalog.pg_namespace n on n.oid = p.pronamespace
where n.nspname in ('public','private')
  and p.proname in (
    'job_contains_contact_info','validate_job_payload','make_egypt_location',
    'job_duration_interval','set_pharmacy_location','create_job','update_job',
    'close_job','reopen_job','search_jobs','get_job_details'
  )
order by p.proname,n.nspname;

-- Expected: PUBLIC and anon have no EXECUTE rows. Authenticated has EXECUTE
-- only for public wrappers and their directly called private implementations,
-- not for the four internal validation helpers.
select rp.grantee, rp.routine_schema, rp.routine_name, rp.privilege_type
from information_schema.routine_privileges rp
where rp.routine_schema in ('public','private')
  and rp.routine_name in (
    'job_contains_contact_info','validate_job_payload','make_egypt_location',
    'job_duration_interval','set_pharmacy_location','create_job','update_job',
    'close_job','reopen_job','search_jobs','get_job_details'
  )
order by rp.routine_name,rp.routine_schema,rp.grantee;

-- Expected: the seeker OUT columns contain no location, owner_id, user_id,
-- phone, email, detailed address, license number, or verification data.
select p.specific_schema, p.specific_name, p.parameter_name, p.data_type,
  p.parameter_mode, p.ordinal_position
from information_schema.parameters p
where p.specific_schema = 'public'
  and (p.specific_name like 'search_jobs_%'
    or p.specific_name like 'get_job_details_%')
order by p.specific_name,p.ordinal_position;

-- Expected: the following transaction completes and ROLLBACK removes all
-- fixtures. It calls every new public RPC at least once; each wrapper reaches
-- its private implementation and the applicable internal helpers.
begin;

insert into auth.users(id,email) values
 ('8a000000-0000-0000-0000-000000000001','step8a-manual-owner@example.com'),
 ('8a000000-0000-0000-0000-000000000002','step8a-manual-seeker@example.com')
on conflict(id) do nothing;
insert into public.user_roles(user_id,role) values
 ('8a000000-0000-0000-0000-000000000001','pharmacy_owner')
on conflict do nothing;
insert into public.governorates(id,name_ar,name_en,is_active)
overriding system value values(986,'محافظة فحص يدوي','Step 8A Manual',true)
on conflict(id) do update set is_active=true;
insert into public.pharmacies(
 id,owner_id,name,license_holder_name,manager_name,license_number,
 governorate_id,address,status
) values(
 '8a100000-0000-0000-0000-000000000001',
 '8a000000-0000-0000-0000-000000000001','صيدلية فحص يدوي',
 'أحمد محمد علي','محمود حسن علي','S8A-MANUAL',986,
 'عنوان صيدلية الفحص اليدوي الطويل','unverified'
);

set local role authenticated;
set local "request.jwt.claims" to
 '{"sub":"8a000000-0000-0000-0000-000000000001","role":"authenticated"}';

select public.set_pharmacy_location(
 '8a100000-0000-0000-0000-000000000001',30.0444,31.2357);

set local role postgres;
update public.pharmacies as p set status='verified'
where p.id='8a100000-0000-0000-0000-000000000001';
set local role authenticated;
set local "request.jwt.claims" to
 '{"sub":"8a000000-0000-0000-0000-000000000001","role":"authenticated"}';

create temp table step8a_manual_job on commit drop as
select public.create_job(
 '8a100000-0000-0000-0000-000000000001','Manual pharmacist job',
 'A complete manual happy path job description','both','full_time','Downtown',
 500000,800000,'month',true,false,7
) as job_id;

select public.update_job(j.job_id,'Updated manual job',
 'The updated manual happy path description','pharmacist','part_time',
 'Downtown',600000,null,'month',null,true)
from step8a_manual_job as j;

set local "request.jwt.claims" to
 '{"sub":"8a000000-0000-0000-0000-000000000002","role":"authenticated"}';
select s.job_id,s.title,s.target_role,s.employment_type,s.area,
 s.salary_min_piasters,s.salary_max_piasters,s.salary_period,
 s.housing_provided,s.transport_allowance,s.governorate_id,
 s.governorate_name_ar,s.governorate_name_en,s.pharmacy_name,
 s.created_at,s.expires_at,s.distance_km
from public.search_jobs(986,null,null,null,null,30.0444,31.2357,5) as s;
select d.job_id,d.title,d.description,d.target_role,d.employment_type,d.area,
 d.salary_min_piasters,d.salary_max_piasters,d.salary_period,
 d.housing_provided,d.transport_allowance,d.governorate_id,
 d.governorate_name_ar,d.governorate_name_en,d.pharmacy_name,
 d.created_at,d.expires_at,d.distance_km
from public.get_job_details((select j.job_id from step8a_manual_job as j)) as d;

set local "request.jwt.claims" to
 '{"sub":"8a000000-0000-0000-0000-000000000001","role":"authenticated"}';
select public.close_job(j.job_id) from step8a_manual_job as j;
select public.reopen_job(j.job_id,14) from step8a_manual_job as j;

rollback;

-- Expected query-plan shape after representative data exists: the radius
-- predicate can use idx_pharmacies_location and active listing scans can use
-- idx_jobs_open_keyset/idx_jobs_open_pharmacy. Planner choices vary on tiny
-- tables, so absence in a development plan is not alone a failure.
explain (costs off)
select j.id
from public.jobs j
join public.pharmacies p on p.id=j.pharmacy_id
where j.status='open' and j.expires_at>now()
  and p.status='verified' and p.location is not null
  and extensions.st_dwithin(
    p.location,
    extensions.st_setsrid(
      extensions.st_makepoint(31.2357,30.0444),4326
    )::extensions.geography,
    10000.0
  )
order by j.created_at desc,j.id desc
limit 20;

-- MANUAL TWO-SESSION CONCURRENCY CHECK.
-- Preparation, run once as postgres. Expected: exactly 19 non-expired open
-- jobs exist for the fixture pharmacy. Replace the UUIDs only if they collide.
--
-- insert into auth.users(id,email) values
--  ('8a200000-0000-0000-0000-000000000001','step8a-race@example.com');
-- insert into public.user_roles(user_id,role) values
--  ('8a200000-0000-0000-0000-000000000001','pharmacy_owner');
-- insert into public.pharmacies(id,owner_id,name,license_holder_name,manager_name,
--  license_number,governorate_id,address,status,location) values(
--  '8a210000-0000-0000-0000-000000000001',
--  '8a200000-0000-0000-0000-000000000001','صيدلية اختبار تزامن',
--  'أحمد محمد علي','محمود حسن علي','S8A-RACE',1,
--  'عنوان صيدلية اختبار التزامن الطويل','verified',
--  extensions.st_setsrid(extensions.st_makepoint(31.2,30.0),4326)
--    ::extensions.geography);
-- insert into public.jobs(pharmacy_id,owner_id,title,description,target_role,
--  employment_type,governorate_id,status,expires_at,created_at)
-- select '8a210000-0000-0000-0000-000000000001',
--  '8a200000-0000-0000-0000-000000000001','Race fixture job '||n,
--  'A valid concurrency fixture job description','pharmacist','full_time',1,
--  'open',now()+interval '7 days',now()-interval '2 days'
-- from generate_series(1,19) n;
--
-- Session A and Session B: run BEGIN and the same role/JWT setup in each, then
-- call create_job concurrently. Do not commit Session A until Session B is
-- waiting on the profile lock.
--
-- begin;
-- set local role authenticated;
-- set local "request.jwt.claims" to
--  '{"sub":"8a200000-0000-0000-0000-000000000001","role":"authenticated"}';
-- select public.create_job(
--  '8a210000-0000-0000-0000-000000000001','Concurrent job title',
--  'A valid concurrent creation description','pharmacist','full_time',null,
--  null,null,null,false,false,7);
--
-- Expected: Session B waits. Commit Session A. Session A succeeds; Session B
-- then raises too_many_open_jobs after acquiring the profile lock and recounting.
-- Commit or roll back Session B, then remove the fixtures as postgres.

-- Privacy note: search returns only a distance rounded to 0.5 km and never the
-- stored point. Repeated searches with different caller coordinates can still
-- approximate a pharmacy's position; rounding is not a non-disclosure proof.
