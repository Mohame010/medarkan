-- pgTAP tests for Step 8a pharmacy locations and jobs.
-- Execution: supabase test db

begin;
select * from no_plan();

select ok(exists(select 1 from information_schema.columns
  where table_schema='public' and table_name='jobs' and column_name='center_code'),
  'Jobs have a structured center code');
select ok(exists(select 1 from information_schema.columns
  where table_schema='public' and table_name='jobs' and column_name='questions'),
  'Jobs have optional screening questions');
select ok(to_regprocedure(
  'public.create_job(uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,integer)'
) is null, 'Legacy public create job RPC cannot bypass structured location');
select ok(has_function_privilege('authenticated',
  'public.create_job(uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,integer,text,text,text,jsonb)',
  'execute'), 'Authenticated owners can use structured job creation');
select ok(not has_function_privilege('authenticated',
  'private.create_job(uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,integer)',
  'execute'), 'Legacy private job creation is not client executable');

insert into auth.users (id, email) values
  ('81000000-0000-0000-0000-000000000001', 's8-owner@example.com'),
  ('81000000-0000-0000-0000-000000000002', 's8-other@example.com'),
  ('81000000-0000-0000-0000-000000000003', 's8-no-role@example.com'),
  ('81000000-0000-0000-0000-000000000004', 's8-limit@example.com'),
  ('81000000-0000-0000-0000-000000000005', 's8-admin@example.com'),
  ('81000000-0000-0000-0000-000000000006', 's8-open-limit@example.com'),
  ('81000000-0000-0000-0000-000000000007', 's8-missing-profile@example.com')
on conflict (id) do nothing;

delete from public.profiles
where id = '81000000-0000-0000-0000-000000000007';

insert into public.user_roles (user_id, role) values
  ('81000000-0000-0000-0000-000000000001', 'pharmacy_owner'),
  ('81000000-0000-0000-0000-000000000001', 'pharmacist'),
  ('81000000-0000-0000-0000-000000000002', 'pharmacy_owner'),
  ('81000000-0000-0000-0000-000000000004', 'pharmacy_owner'),
  ('81000000-0000-0000-0000-000000000006', 'pharmacy_owner')
on conflict do nothing;

insert into public.admin_users (user_id)
values ('81000000-0000-0000-0000-000000000005')
on conflict do nothing;

insert into public.governorates (id, name_ar, name_en, is_active)
overriding system value values
  (981, 'محافظة اختبار 8أ', 'Step 8A Main', true),
  (982, 'محافظة بحث 8أ', 'Step 8A Search', true),
  (983, 'محافظة صفحات 8أ', 'Step 8A Paging', true),
  (984, 'محافظة مسافة 8أ', 'Step 8A Distance', true),
  (985, 'محافظة تحقق 8أ', 'Step 8A Verification', true)
on conflict (id) do update set is_active = true;

insert into public.pharmacies (
  id, owner_id, name, license_holder_name, manager_name,
  license_number, governorate_id, address, status, location
) values
  ('82000000-0000-0000-0000-000000000001','81000000-0000-0000-0000-000000000001',
   'صيدلية أساسية','أحمد محمد علي','محمود حسن علي','S8-MAIN',981,
   'عنوان صيدلية اختبار أساسي طويل','verified',
   extensions.st_setsrid(extensions.st_makepoint(31.20,30.00),4326)::extensions.geography),
  ('82000000-0000-0000-0000-000000000002','81000000-0000-0000-0000-000000000002',
   'صيدلية أخرى','أحمد محمد علي','محمود حسن علي','S8-OTHER',981,
   'عنوان صيدلية اختبار أخرى طويل','verified',
   extensions.st_setsrid(extensions.st_makepoint(31.21,30.01),4326)::extensions.geography),
  ('82000000-0000-0000-0000-000000000003','81000000-0000-0000-0000-000000000001',
   'صيدلية بلا موقع','أحمد محمد علي','محمود حسن علي','S8-NOLOC',981,
   'عنوان صيدلية اختبار بلا موقع','verified',null),
  ('82000000-0000-0000-0000-000000000004','81000000-0000-0000-0000-000000000001',
   'صيدلية غير موثقة','أحمد محمد علي','محمود حسن علي','S8-UNVER',981,
   'عنوان صيدلية اختبار غير موثق','unverified',null),
  ('82000000-0000-0000-0000-000000000005','81000000-0000-0000-0000-000000000001',
   'صيدلية معلقة','أحمد محمد علي','محمود حسن علي','S8-PEND',981,
   'عنوان صيدلية اختبار معلقة طويل','pending',null),
  ('82000000-0000-0000-0000-000000000006','81000000-0000-0000-0000-000000000001',
   'صيدلية مرفوضة','أحمد محمد علي','محمود حسن علي','S8-REJ',981,
   'عنوان صيدلية اختبار مرفوضة طويل','rejected',null),
  ('82000000-0000-0000-0000-000000000007','81000000-0000-0000-0000-000000000004',
   'صيدلية حد يومي','أحمد محمد علي','محمود حسن علي','S8-DAY',981,
   'عنوان صيدلية اختبار حد يومي','verified',
   extensions.st_setsrid(extensions.st_makepoint(31.22,30.02),4326)::extensions.geography),
  ('82000000-0000-0000-0000-000000000008','81000000-0000-0000-0000-000000000006',
   'صيدلية حد مفتوح','أحمد محمد علي','محمود حسن علي','S8-OPEN',981,
   'عنوان صيدلية اختبار حد مفتوح','verified',
   extensions.st_setsrid(extensions.st_makepoint(31.23,30.03),4326)::extensions.geography),
  ('82000000-0000-0000-0000-000000000009','81000000-0000-0000-0000-000000000003',
   'صيدلية بلا دور','أحمد محمد علي','محمود حسن علي','S8-NOROLE',981,
   'عنوان صيدلية اختبار بلا دور','verified',null),
  ('82000000-0000-0000-0000-000000000010','81000000-0000-0000-0000-000000000007',
   'صيدلية ملف مفقود','أحمد محمد علي','محمود حسن علي','S8-NOPROFILE',981,
   'عنوان صيدلية اختبار ملف مفقود','unverified',null);

-- Execute privileges are restricted to authenticated, including private wrappers.
select ok(not has_function_privilege('anon',
  'public.set_pharmacy_location(uuid,double precision,double precision)','EXECUTE'),
  'Anon cannot execute set_pharmacy_location');
select ok(not has_function_privilege('anon',
  'public.create_job(uuid,text,text,text,text,text,integer,integer,text,boolean,boolean,integer)','EXECUTE'),
  'Anon cannot execute create_job');
select ok(not has_function_privilege('anon',
  'public.update_job(uuid,text,text,text,text,text,integer,integer,text,boolean,boolean)','EXECUTE'),
  'Anon cannot execute update_job');
select ok(not has_function_privilege('anon','public.close_job(uuid)','EXECUTE'),
  'Anon cannot execute close_job');
select ok(not has_function_privilege('anon','public.reopen_job(uuid,integer)','EXECUTE'),
  'Anon cannot execute reopen_job');
select ok(not has_function_privilege('anon',
  'public.search_jobs(smallint,text,text,boolean,boolean,double precision,double precision,integer,integer,timestamp with time zone,uuid)','EXECUTE'),
  'Anon cannot execute search_jobs');
select ok(not has_function_privilege('anon','public.get_job_details(uuid)','EXECUTE'),
  'Anon cannot execute get_job_details');
select results_eq(
  $$ select count(*)::integer from information_schema.routine_privileges
     where grantee = 'PUBLIC' and routine_schema in ('public','private')
       and routine_name in ('set_pharmacy_location','create_job','update_job',
         'close_job','reopen_job','search_jobs','get_job_details',
         'job_contains_contact_info','validate_job_payload',
         'make_egypt_location','job_duration_interval') $$,
  $$ values (0) $$,
  'PUBLIC has no execute grant on any Step 8a function');
select ok(not has_function_privilege('authenticated',
  'private.validate_job_payload(text,text,text,text,text,integer,integer,text,boolean,boolean)','EXECUTE'),
  'Authenticated cannot execute internal payload validation directly');
select results_eq(
  $$ select count(*)::integer from information_schema.routine_privileges
     where grantee = 'anon' and routine_schema in ('public','private')
       and routine_name in ('set_pharmacy_location','create_job','update_job',
         'close_job','reopen_job','search_jobs','get_job_details',
         'job_contains_contact_info','validate_job_payload',
         'make_egypt_location','job_duration_interval') $$,
  $$ values (0) $$,
  'Anon has no execute grant on any Step 8a function');
select results_eq(
  $$ select count(*)::integer from information_schema.routine_privileges
     where grantee = 'authenticated' and routine_schema = 'private'
       and routine_name in ('job_contains_contact_info','validate_job_payload',
         'make_egypt_location','job_duration_interval') $$,
  $$ values (0) $$,
  'Authenticated cannot execute any internal Step 8a validation helper');

set local role anon;
select throws_ok($$ select count(*) from public.jobs $$,'42501',null,
  'Anon cannot read jobs');
select throws_ok($$ select count(*) from public.pharmacies $$,'42501',null,
  'Anon still cannot read pharmacies');

set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"81000000-0000-0000-0000-000000000001","role":"authenticated"}';
select lives_ok($$ select id,name,status,location_set from public.pharmacies $$,
  'Current pharmacy columns plus location_set remain readable');
select throws_ok($$ select location from public.pharmacies $$,'42501',null,
  'Owners cannot read pharmacy coordinates');
select throws_ok($$ insert into public.jobs(
  pharmacy_id,owner_id,title,description,target_role,employment_type,
  governorate_id,status,expires_at) values(
  '82000000-0000-0000-0000-000000000001',(select auth.uid()),
  'Valid title','A sufficiently long description','pharmacist','full_time',981,
  'open',now()+interval '7 days') $$,'42501',null,
  'Clients cannot insert jobs directly');
select throws_ok($$ update public.jobs set status='closed' where false $$,
  '42501',null,'Clients cannot update jobs directly');
select throws_ok($$ delete from public.jobs where false $$,
  '42501',null,'Clients cannot delete jobs directly');

set local "request.jwt.claims" to
  '{"sub":"81000000-0000-0000-0000-000000000007","role":"authenticated"}';
select throws_ok($$ select public.set_pharmacy_location(
  '82000000-0000-0000-0000-000000000010',30.0,31.2) $$,
  null,'profile_missing','Missing profile is rejected before mutation');
set local "request.jwt.claims" to '{"role":"authenticated"}';
select throws_ok($$ select public.search_jobs() $$,
  null,'unauthorized','Authenticated role without a subject is rejected');

-- Location validation, ownership, and locking.
set local "request.jwt.claims" to
  '{"sub":"81000000-0000-0000-0000-000000000003","role":"authenticated"}';
select throws_ok($$ select public.set_pharmacy_location(
  '82000000-0000-0000-0000-000000000009',30.0,31.2) $$,
  null,'wrong_role','Owner without pharmacy_owner role is rejected');
set local "request.jwt.claims" to
  '{"sub":"81000000-0000-0000-0000-000000000001","role":"authenticated"}';
select throws_ok($$ select public.set_pharmacy_location(
  '82000000-0000-0000-0000-000000000004',null,31.2) $$,
  null,'invalid_location','Partial coordinates are rejected');
select throws_ok($$ select public.set_pharmacy_location(
  '82000000-0000-0000-0000-000000000004',null,null) $$,
  null,'invalid_location','Null coordinates are rejected');
select throws_ok($$ select public.set_pharmacy_location(
  '82000000-0000-0000-0000-000000000004',20.0,31.2) $$,
  null,'invalid_location','Out-of-range coordinates are rejected');
select throws_ok($$ select public.set_pharmacy_location(
  '82000000-0000-0000-0000-000000000004','NaN'::double precision,31.2) $$,
  null,'invalid_location','NaN coordinates are rejected');
select lives_ok($$ select public.set_pharmacy_location(
  '82000000-0000-0000-0000-000000000004',21.5,24.5) $$,
  'Egypt bounding-box minimum is accepted');
select lives_ok($$ select public.set_pharmacy_location(
  '82000000-0000-0000-0000-000000000004',31.9,36.9) $$,
  'Unverified pharmacy location can be overwritten');
select lives_ok($$ select public.set_pharmacy_location(
  '82000000-0000-0000-0000-000000000003',30.0,31.2) $$,
  'Verified pharmacy without a location can set its first location');
select throws_ok($$ select public.set_pharmacy_location(
  '82000000-0000-0000-0000-000000000003',30.1,31.3) $$,
  null,'location_locked','Verified pharmacy location locks after first set');
select is((select location_set from public.pharmacies
  where id='82000000-0000-0000-0000-000000000003'),true,
  'Generated location_set follows location');
select throws_ok($$ select public.set_pharmacy_location(
  '82000000-0000-0000-0000-000000000002',30.0,31.2) $$,
  null,'pharmacy_not_found','Another owner cannot set a pharmacy location');

-- Pharmacy state and location gates.
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000004','Valid job title',
  'A valid description long enough for testing','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'pharmacy_not_verified',
  'Unverified pharmacy cannot publish');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000005','Valid job title',
  'A valid description long enough for testing','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'pharmacy_not_verified',
  'Pending pharmacy cannot publish');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000006','Valid job title',
  'A valid description long enough for testing','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'pharmacy_not_verified',
  'Rejected pharmacy cannot publish');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000002','Valid job title',
  'A valid description long enough for testing','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'pharmacy_not_found',
  'Another owner cannot create a job for the pharmacy');
set local role postgres;
update public.pharmacies set location=null
  where id='82000000-0000-0000-0000-000000000003';
set local role authenticated;
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000003','Valid job title',
  'A valid description long enough for testing','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'pharmacy_location_required',
  'Verified pharmacy without location cannot publish');

-- Stable payload errors and contact deterrence.
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','bad',
  'A valid description long enough for testing','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'invalid_title','Short title is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title','too short',
  'pharmacist','full_time',null,null,null,null,false,false,7) $$,
  null,'invalid_description','Short description is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'A valid description long enough for testing','pharmacist','full_time','x',
  null,null,null,false,false,7) $$,null,'invalid_area','Invalid area is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'A valid description long enough for testing','owner','full_time',null,
  null,null,null,false,false,7) $$,null,'invalid_target_role','Invalid role is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'A valid description long enough for testing','pharmacist','temporary',null,
  null,null,null,false,false,7) $$,null,'invalid_employment_type',
  'Invalid employment type is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'A valid description long enough for testing','pharmacist','full_time',null,
  5000,4000,'month',false,false,7) $$,null,'invalid_salary',
  'Minimum salary cannot exceed maximum');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'A valid description long enough for testing','pharmacist','full_time',null,
  5000,null,null,false,false,7) $$,null,'invalid_salary',
  'A salary bound requires a salary period');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'A valid description long enough for testing','pharmacist','full_time',null,
  null,null,'month',false,false,7) $$,null,'invalid_salary',
  'Salary period without a bound is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'Call 12345678 for this opportunity','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'contact_info_not_allowed',
  'Eight consecutive digits are rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'Call ١٢٣٤٥٦٧٨ for this opportunity','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'contact_info_not_allowed',
  'Arabic-Indic digit run is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'Apply through https://example.org today','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'contact_info_not_allowed',
  'HTTP link is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'Apply through www.example.org today','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'contact_info_not_allowed',
  'WWW link is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'Apply through t.me/pharmacy today','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'contact_info_not_allowed',
  'Telegram link is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'Apply through wa.me/pharmacy today','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'contact_info_not_allowed',
  'WhatsApp link is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'Apply through example.com today','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'contact_info_not_allowed',
  'Dot-com link is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'Message @pharmacy_jobs for details','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'contact_info_not_allowed',
  'Handle is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'Call 0100 123 4567 for details','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'contact_info_not_allowed',
  'Spaced Egyptian mobile is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'Call 010-1234-5678 for details','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'contact_info_not_allowed',
  'Hyphenated Egyptian mobile is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'Call +20 100 123 4567 for details','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'contact_info_not_allowed',
  'International Egyptian mobile is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'Call (010) 12345678 for details','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'contact_info_not_allowed',
  'Parenthesized Egyptian mobile is rejected');
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000001','Valid job title',
  'A valid description long enough for testing','pharmacist','full_time',null,
  null,null,null,false,false,8) $$,null,'invalid_duration',
  'Unsupported duration is rejected');

create temp table s8_safe_jobs(job_id uuid) on commit drop;
insert into s8_safe_jobs select public.create_job(
  '82000000-0000-0000-0000-000000000001','Salary range job',
  'Salary is 5000-7000 and the role is open','pharmacist','full_time',null,
  5000,7000,'month',null,null,7);
insert into s8_safe_jobs select public.create_job(
  '82000000-0000-0000-0000-000000000001','Working hours job',
  'Working hours are from 9 to 5 every day','intern','shift',null,
  null,null,null,false,false,7);
insert into s8_safe_jobs select public.create_job(
  '82000000-0000-0000-0000-000000000001','Experience job',
  'Applicants need 3 years experience','both','part_time',null,
  null,900000,'month',false,false,7);
select is((select count(*)::integer from s8_safe_jobs),3,
  'Safe separated numbers and ordinary experience text pass');
select results_eq(
  $$ select housing_provided,transport_allowance from public.jobs
     where id=(select job_id from s8_safe_jobs limit 1) $$,
  $$ values(false,false) $$,
  'Null housing and transport normalize to false');

-- Owner-only direct reads and lifecycle rules.
create temp table s8_main_job on commit drop as
select public.create_job(
  '82000000-0000-0000-0000-000000000001','Main pharmacist role',
  'This is the main valid job description','both','full_time','Nasr City',
  500000,null,'month',true,false,7) as id;
select lives_ok($$ select title,description,owner_id from public.jobs $$,
  'Owner can directly read every owner-needed job column');
select lives_ok($$ select public.update_job((select id from s8_main_job),
  'Updated pharmacist role','This description remains valid after update',
  'pharmacist','part_time','Nasr City',500000,700000,'month',true,false) $$,
  'Valid open unexpired job can be updated');
set local role postgres;
update public.jobs set expires_at=now()-interval '1 minute'
  where id=(select id from s8_main_job);
set local role authenticated;
select throws_ok($$ select public.update_job((select id from s8_main_job),
  'Updated pharmacist role','This description remains valid after update',
  'pharmacist','part_time','Nasr City',null,null,null,false,false) $$,
  null,'invalid_state','Expired-open job cannot be updated');
select lives_ok($$ select public.reopen_job((select id from s8_main_job),14) $$,
  'Expired-open job can be reopened');
select throws_ok($$ select public.reopen_job((select id from s8_main_job),14) $$,
  null,'invalid_state','Valid open job cannot be reopened');
select lives_ok($$ select public.close_job((select id from s8_main_job)) $$,
  'Valid open job can be closed');
set local role postgres;
update public.pharmacies set status='rejected'
where id='82000000-0000-0000-0000-000000000001';
set local role authenticated;
select throws_ok($$ select public.reopen_job((select id from s8_main_job),30) $$,
  null,'pharmacy_not_verified','Reopen requires a verified pharmacy');
set local role postgres;
update public.pharmacies set status='verified',location=null
where id='82000000-0000-0000-0000-000000000001';
set local role authenticated;
select throws_ok($$ select public.reopen_job((select id from s8_main_job),30) $$,
  null,'pharmacy_location_required','Reopen requires a pharmacy location');
set local role postgres;
update public.pharmacies set location=extensions.st_setsrid(
  extensions.st_makepoint(31.20,30.00),4326)::extensions.geography
where id='82000000-0000-0000-0000-000000000001';
set local role authenticated;
select lives_ok($$ select public.reopen_job((select id from s8_main_job),30) $$,
  'Closed job can be reopened');

set local role postgres;
insert into public.jobs(id,pharmacy_id,owner_id,title,description,target_role,
 employment_type,governorate_id,status,expires_at,created_at) values(
 '83000000-0000-0000-0000-000000000001',
 '82000000-0000-0000-0000-000000000001',
 '81000000-0000-0000-0000-000000000001','Expired close job',
 'This expired job remains closable by its owner','pharmacist','full_time',981,
 'open',now()-interval '1 day',now()-interval '2 days');
set local role authenticated;
select lives_ok($$ select public.close_job(
  '83000000-0000-0000-0000-000000000001') $$,
  'Expired-open job can be closed');

set local "request.jwt.claims" to
  '{"sub":"81000000-0000-0000-0000-000000000002","role":"authenticated"}';
select is((select count(*)::integer from public.jobs),0,
  'Another owner cannot directly select jobs');
select throws_ok($$ select public.update_job((select id from s8_main_job),
  'Updated pharmacist role','This description remains valid after update',
  'pharmacist','part_time',null,null,null,null,false,false) $$,
  null,'job_not_found','Another owner cannot update a job');
select throws_ok($$ select public.close_job((select id from s8_main_job)) $$,
  null,'job_not_found','Another owner cannot close a job');
select throws_ok($$ select public.reopen_job((select id from s8_main_job),7) $$,
  null,'job_not_found','Another owner cannot reopen a job');

-- Rolling daily and active-open limits.
set local role postgres;
insert into public.jobs(pharmacy_id,owner_id,title,description,target_role,
 employment_type,governorate_id,status,expires_at,created_at)
select '82000000-0000-0000-0000-000000000007',
 '81000000-0000-0000-0000-000000000004','Daily limit job '||n,
 'A valid daily limit fixture description','pharmacist','full_time',981,
 'closed',now()+interval '7 days',now()-interval '1 hour'
from generate_series(1,10) n;
set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"81000000-0000-0000-0000-000000000004","role":"authenticated"}';
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000007','Eleventh daily job',
  'A valid description for the daily limit test','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'too_many_jobs_today',
  'Eleventh job in rolling 24 hours is rejected');

set local role postgres;
insert into public.jobs(pharmacy_id,owner_id,title,description,target_role,
 employment_type,governorate_id,status,expires_at,created_at)
select '82000000-0000-0000-0000-000000000008',
 '81000000-0000-0000-0000-000000000006','Open limit job '||n,
 'A valid active-open limit fixture description','pharmacist','full_time',981,
 'open',now()+interval '7 days',now()-interval '2 days'
from generate_series(1,20) n;
insert into public.jobs(id,pharmacy_id,owner_id,title,description,target_role,
 employment_type,governorate_id,status,expires_at,created_at) values(
 '83000000-0000-0000-0000-000000000099',
 '82000000-0000-0000-0000-000000000008',
 '81000000-0000-0000-0000-000000000006','Closed reopen limit',
 'A closed job used for the reopen limit test','pharmacist','full_time',981,
 'closed',now()-interval '1 day',now()-interval '2 days');
set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"81000000-0000-0000-0000-000000000006","role":"authenticated"}';
select throws_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000008','Twenty first open',
  'A valid description for active-open limit','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,null,'too_many_open_jobs',
  'Twenty-first non-expired open job is rejected');
select throws_ok($$ select public.reopen_job(
  '83000000-0000-0000-0000-000000000099',7) $$,
  null,'too_many_open_jobs','Reopen also enforces the 20 active-open limit');
set local role postgres;
update public.jobs set expires_at=now()-interval '1 minute'
where pharmacy_id='82000000-0000-0000-0000-000000000008';
set local role authenticated;
select lives_ok($$ select public.create_job(
  '82000000-0000-0000-0000-000000000008','Expired slots ignored',
  'Expired open jobs do not consume active slots','pharmacist','full_time',null,
  null,null,null,false,false,7) $$,
  'Expired open jobs do not count toward the 20-job limit');

-- Search fixtures, visibility, filters, distance, and keyset pagination.
set local role postgres;
insert into public.pharmacies(id,owner_id,name,license_holder_name,manager_name,
 license_number,governorate_id,address,status,location) values
 ('82000000-0000-0000-0000-000000000020','81000000-0000-0000-0000-000000000001',
  'صيدلية البحث','أحمد محمد علي','محمود حسن علي','S8-SEARCH',982,
  'عنوان صيدلية البحث الطويل','verified',
  extensions.st_setsrid(extensions.st_makepoint(31.20,30.006),4326)::extensions.geography),
 ('82000000-0000-0000-0000-000000000021','81000000-0000-0000-0000-000000000001',
  'صيدلية مخفية','أحمد محمد علي','محمود حسن علي','S8-HIDDEN',982,
  'عنوان صيدلية البحث المخفية','unverified',
  extensions.st_setsrid(extensions.st_makepoint(31.20,30.006),4326)::extensions.geography),
 ('82000000-0000-0000-0000-000000000022','81000000-0000-0000-0000-000000000001',
  'صيدلية الصفحات','أحمد محمد علي','محمود حسن علي','S8-PAGE',983,
  'عنوان صيدلية الصفحات الطويل','verified',
  extensions.st_setsrid(extensions.st_makepoint(31.20,30.00),4326)::extensions.geography);
insert into public.jobs(id,pharmacy_id,owner_id,title,description,target_role,
 employment_type,governorate_id,housing_provided,transport_allowance,status,
 expires_at,created_at) values
 ('83000000-0000-0000-0000-000000000020','82000000-0000-0000-0000-000000000020',
  '81000000-0000-0000-0000-000000000001','Visible both role',
  'A visible searchable job description','both','shift',982,true,true,'open',
  now()+interval '7 days',now()-interval '10 minutes'),
 ('83000000-0000-0000-0000-000000000021','82000000-0000-0000-0000-000000000020',
  '81000000-0000-0000-0000-000000000001','Closed hidden role',
  'A closed hidden job description','pharmacist','full_time',982,false,false,
  'closed',now()+interval '7 days',now()-interval '11 minutes'),
 ('83000000-0000-0000-0000-000000000022','82000000-0000-0000-0000-000000000020',
  '81000000-0000-0000-0000-000000000001','Expired hidden role',
  'An expired hidden job description','pharmacist','full_time',982,false,false,
  'open',now()-interval '1 minute',now()-interval '12 minutes'),
 ('83000000-0000-0000-0000-000000000023','82000000-0000-0000-0000-000000000021',
  '81000000-0000-0000-0000-000000000001','Unverified hidden role',
  'An unverified hidden job description','pharmacist','full_time',982,false,false,
  'open',now()+interval '7 days',now()-interval '13 minutes');
insert into public.jobs(id,pharmacy_id,owner_id,title,description,target_role,
 employment_type,governorate_id,status,expires_at,created_at) values(
 '83000000-0000-0000-0000-000000000024',
 '82000000-0000-0000-0000-000000000003',
 '81000000-0000-0000-0000-000000000001','No location hidden role',
 'A no-location hidden job description','pharmacist','full_time',981,
 'open',now()+interval '7 days',now()-interval '14 minutes');
insert into public.jobs(id,pharmacy_id,owner_id,title,description,target_role,
 employment_type,governorate_id,status,expires_at,created_at)
select ('83000000-0000-0000-0000-00000000003'||n)::uuid,
 '82000000-0000-0000-0000-000000000022',
 '81000000-0000-0000-0000-000000000001','Paging job '||n,
 'A valid paging fixture job description','pharmacist','full_time',983,
 'open',now()+interval '7 days','2026-10-17 10:00:00+00'::timestamptz
from generate_series(1,3) n;

set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"81000000-0000-0000-0000-000000000003","role":"authenticated"}';
select is((select count(*)::integer from public.search_jobs(982)),1,
  'A user with no roles can search and only visible jobs are returned');
select is((select count(*)::integer from public.search_jobs(
  982,'pharmacist','shift',true,true)),1,
  'Role both matches pharmacist and boolean/employment filters');
select is((select count(*)::integer from public.search_jobs(
  982,'intern','shift',true,true)),1,
  'Role both matches intern');
select is((select distance_km from public.search_jobs(
  982,null,null,null,null,30.0,31.2,5)),0.5::numeric,
  'Distance is rounded to the nearest 0.5 km');
select is((select count(*)::integer from public.search_jobs(
  982,null,null,null,null,31.0,31.2,1)),0,
  'Radius filtering excludes distant jobs');
select is((select distance_km from public.search_jobs(982)),null::numeric,
  'Distance is null without a location filter');
select throws_ok($$ select * from public.search_jobs(
  982,null,null,null,null,30.0,null,5) $$,null,'invalid_filter',
  'Partial location filter is rejected');
select throws_ok($$ select * from public.search_jobs(
  982,null,null,null,null,30.0,31.2,101) $$,null,'invalid_filter',
  'Radius above 100 km is rejected');
select throws_ok($$ select * from public.search_jobs(999) $$,
  null,'unknown_reference','Unknown governorate filter is rejected');
select throws_ok($$ select * from public.search_jobs(
  982,null,null,null,null,null,null,null,20,now(),null) $$,
  null,'invalid_filter','Partial keyset cursor is rejected');
select results_eq(
  $$ select description from public.get_job_details(
       '83000000-0000-0000-0000-000000000020') $$,
  $$ values ('A visible searchable job description'::text) $$,
  'Visible job details include description');
select throws_ok($$ select * from public.get_job_details(
  '83000000-0000-0000-0000-000000000021') $$,
  null,'job_not_found','Closed job details are hidden');
select throws_ok($$ select * from public.get_job_details(
  '83000000-0000-0000-0000-000000000024') $$,
  null,'job_not_found','Job at a pharmacy without location is hidden');
select is((select count(*)::integer from public.search_jobs(
  983,null,null,null,null,null,null,null,0)),1,
  'Search limit is clamped to at least one');

create temp table s8_page1 on commit drop as
select * from public.search_jobs(983,null,null,null,null,null,null,null,2);
create temp table s8_page2 on commit drop as
select * from public.search_jobs(983,null,null,null,null,null,null,null,2,
  (select p.created_at from s8_page1 p order by p.created_at,p.job_id limit 1),
  (select p.job_id from s8_page1 p order by p.created_at,p.job_id limit 1));
select is((select count(*)::integer from (
  select p.job_id from s8_page1 p union select p.job_id from s8_page2 p
) q),3,'Keyset pages contain all jobs without duplicates or gaps');
select results_eq(
  $$ select count(*)::integer from information_schema.parameters p
     where p.specific_schema='public'
       and (p.specific_name like 'search_jobs_%'
         or p.specific_name like 'get_job_details_%')
       and p.parameter_mode in ('OUT','INOUT')
       and p.parameter_name in ('location','owner_id','user_id','phone','email','address') $$,
  $$ values(0) $$,
  'Seeker return metadata exposes no coordinates, ownership, or contact fields');

-- Regression: one existing pharmacy verification flow still reaches approval.
set local role postgres;
insert into public.pharmacies(id,owner_id,name,license_holder_name,manager_name,
 license_number,governorate_id,address,status) values(
 '82000000-0000-0000-0000-000000000030','81000000-0000-0000-0000-000000000001',
 'صيدلية تحقق','أحمد محمد علي','محمود حسن علي','S8-VERIFY',985,
 'عنوان صيدلية تحقق طويل','unverified');
set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"81000000-0000-0000-0000-000000000001","role":"authenticated"}';
create temp table s8_verification on commit drop as
select * from public.start_pharmacy_verification(
  '82000000-0000-0000-0000-000000000030','manager','national_id',
  'محمود حسن علي',true);
set local role postgres;
insert into storage.objects(id,bucket_id,name,owner_id,metadata)
select extensions.gen_random_uuid(),'pharmacist-verification',
 '81000000-0000-0000-0000-000000000001/'||v.upload_batch_id::text||'/'||s.slot,
 '81000000-0000-0000-0000-000000000001'::uuid,
 '{"mimetype":"image/jpeg"}'::jsonb
from s8_verification v
cross join unnest(array['id-front.jpg','id-back.jpg','license.jpg','facade.jpg']) s(slot);
set local role authenticated;
set local "request.jwt.claims" to
  '{"sub":"81000000-0000-0000-0000-000000000001","role":"authenticated"}';
select lives_ok($$ select public.submit_pharmacy_verification(
  (select request_id from s8_verification)) $$,
  'Existing pharmacy verification submission still works');
set local "request.jwt.claims" to
  '{"sub":"81000000-0000-0000-0000-000000000005","role":"authenticated","aal":"aal2"}';
select lives_ok($$ select * from public.admin_claim_pharmacy_verification(
  (select request_id from s8_verification)) $$,
  'Existing admin claim still works');
select lives_ok($$ select public.admin_decide_pharmacy_verification(
  (select request_id from s8_verification),'approve',null) $$,
  'Existing admin approval still works');
select results_eq(
  $$ select p.status from public.pharmacies p
     where p.id='82000000-0000-0000-0000-000000000030' $$,
  $$ values('verified'::text) $$,
  'Existing verification flow still verifies the specific pharmacy');

select * from finish();
rollback;
