-- Step 9a manual checks for the development SQL Editor.
-- Do not run against production. Every check states its expected result.

-- PRE-APPLY CHECK.
-- Expected: no rows. If any row exists, stop and inspect the conflicting object.
select n.nspname as schema_name, c.relname as object_name, c.relkind
from pg_catalog.pg_class as c
join pg_catalog.pg_namespace as n on n.oid=c.relnamespace
where n.nspname='public'
  and c.relname in ('plans','subscriptions','applications');

-- Expected: plans, subscriptions, and applications all have RLS enabled.
select c.relname, c.relrowsecurity
from pg_catalog.pg_class as c
join pg_catalog.pg_namespace as n on n.oid=c.relnamespace
where n.nspname='public'
  and c.relname in ('plans','subscriptions','applications')
order by c.relname;

-- Expected: plans has plans_select_active, subscriptions has
-- subscriptions_select_own, and applications has no client policy.
select p.tablename,p.policyname,p.roles,p.cmd,p.qual,p.with_check
from pg_catalog.pg_policies as p
where p.schemaname='public'
  and p.tablename in ('plans','subscriptions','applications')
order by p.tablename,p.policyname;

-- Expected: authenticated can SELECT plans and subscriptions only. Neither
-- client role can write any Step 9a table, and neither can read applications.
select r.rolname,
 has_table_privilege(r.rolname,'public.plans','select') as plans_select,
 has_table_privilege(r.rolname,'public.plans','insert,update,delete') as plans_write,
 has_table_privilege(r.rolname,'public.subscriptions','select') as subscriptions_select,
 has_table_privilege(r.rolname,'public.subscriptions','insert,update,delete') as subscriptions_write,
 has_table_privilege(r.rolname,'public.applications','select') as applications_select,
 has_table_privilege(r.rolname,'public.applications','insert,update,delete') as applications_write
from pg_catalog.pg_roles as r
where r.rolname in ('anon','authenticated')
order by r.rolname;

-- Expected: two active placeholder plans with zero display prices.
select p.code,p.audience,p.name_ar,p.name_en,p.applications_included,
 p.duration_days,p.price_piasters,p.is_active
from public.plans as p
order by p.code;

-- Expected: all named Step 9a constraints exist and are validated.
select c.conrelid::regclass as table_name,c.conname,c.contype,c.convalidated,
 pg_catalog.pg_get_constraintdef(c.oid) as definition
from pg_catalog.pg_constraint as c
where c.conrelid in (
 'public.plans'::regclass,'public.subscriptions'::regclass,
 'public.applications'::regclass
)
order by c.conrelid::regclass::text,c.conname;

-- Expected: all required quota, keyset, ownership, and FK-supporting indexes
-- are present with the documented column order and partial predicates.
select i.tablename,i.indexname,i.indexdef
from pg_catalog.pg_indexes as i
where i.schemaname='public'
  and i.tablename in ('plans','subscriptions','applications')
order by i.tablename,i.indexname;

-- Expected: public functions are SECURITY INVOKER; private functions are
-- SECURITY DEFINER; entitlement/list functions are STABLE; every function has
-- search_path set to the empty string.
select n.nspname,p.proname,p.prosecdef,p.provolatile,p.proconfig,
 pg_catalog.pg_get_function_identity_arguments(p.oid) as identity_arguments
from pg_catalog.pg_proc as p
join pg_catalog.pg_namespace as n on n.oid=p.pronamespace
where n.nspname in ('public','private')
  and p.proname in (
   'application_quota_constants','grant_subscription','get_my_entitlements',
   'apply_to_job','withdraw_application','my_applications',
   'owner_list_applications','owner_set_application_status'
  )
order by p.proname,n.nspname;

-- Expected: no PUBLIC or anon rows. Authenticated has EXECUTE on each public
-- wrapper and its private implementation, but not on application_quota_constants
-- or grant_subscription. service_role has only grant_subscription among the
-- operator/internal functions.
select rp.grantee,rp.routine_schema,rp.routine_name,rp.privilege_type
from information_schema.routine_privileges as rp
where rp.routine_schema in ('public','private')
  and rp.routine_name in (
   'application_quota_constants','grant_subscription','get_my_entitlements',
   'apply_to_job','withdraw_application','my_applications',
   'owner_list_applications','owner_set_application_status'
  )
order by rp.routine_name,rp.routine_schema,rp.grantee;

-- Expected: no owner_list_applications OUT parameter is applicant_id, email,
-- owner_id, job owner metadata, or authentication metadata.
select p.parameter_name,p.data_type,p.ordinal_position
from information_schema.parameters as p
where p.specific_schema='public'
  and p.specific_name like 'owner_list_applications_%'
  and p.parameter_mode in ('OUT','INOUT')
order by p.ordinal_position;

-- OPERATOR GRANT EXAMPLE. Run as the SQL Editor database owner. Replace the
-- UUID, plan code, start time, and note. Expected: one UUID is returned and the
-- new row copies the plan allowance and duration.
-- select private.grant_subscription(
--   'REPLACE_WITH_AUTH_USER_UUID'::uuid,
--   'basic_week',
--   now()
-- ) as subscription_id;
-- update public.subscriptions as s
-- set granted_note='Manual development grant'
-- where s.id='REPLACE_WITH_RETURNED_SUBSCRIPTION_UUID'::uuid;

-- OPERATOR CANCELLATION EXAMPLE. Run as the SQL Editor database owner.
-- Expected: exactly one row changes from active to cancelled. Consumed quota
-- is retained and existing applications are unchanged.
-- update public.subscriptions as s
-- set status='cancelled'
-- where s.id='REPLACE_WITH_SUBSCRIPTION_UUID'::uuid
--   and s.user_id='REPLACE_WITH_AUTH_USER_UUID'::uuid
--   and s.status='active'
-- returning s.id,s.user_id,s.status,s.applications_used,s.applications_limit;

-- FULL HAPPY PATH.
-- Expected: every statement succeeds, the owner sees only consented snapshot
-- fields, quota usage increases consistently, all new functions are called at
-- least once, and ROLLBACK removes every fixture and state change.
begin;

insert into auth.users(id,email,phone) values
 ('9a000000-0000-0000-0000-000000000001','step9a-manual-owner@example.com','+201001111111'),
 ('9a000000-0000-0000-0000-000000000002','step9a-manual-applicant@example.com','+201012345678')
on conflict(id) do nothing;
insert into public.user_roles(user_id,role) values
 ('9a000000-0000-0000-0000-000000000001','pharmacy_owner'),
 ('9a000000-0000-0000-0000-000000000002','pharmacist')
on conflict do nothing;
insert into public.governorates(id,name_ar,name_en,is_active)
overriding system value values(993,'محافظة فحص تطبيقات','Applications Manual',true)
on conflict(id) do update set is_active=true;
insert into public.universities(id,name_ar,name_en,governorate_id,is_active)
overriding system value values(993,'جامعة فحص تطبيقات','Applications Manual University',993,true)
on conflict(id) do update set is_active=true;
update public.profiles as p set full_name=case
 when p.id='9a000000-0000-0000-0000-000000000001' then 'مالك صيدلية يدوي'
 else 'متقدم صيدلي يدوي' end,governorate_id=993
where p.id in (
 '9a000000-0000-0000-0000-000000000001',
 '9a000000-0000-0000-0000-000000000002'
);
insert into public.practitioner_details(user_id,university_id,graduation_year)
values('9a000000-0000-0000-0000-000000000002',993,2025);
insert into public.pharmacies(
 id,owner_id,name,license_holder_name,manager_name,license_number,
 governorate_id,address,status,location
) values(
 '9a100000-0000-0000-0000-000000000001',
 '9a000000-0000-0000-0000-000000000001','صيدلية فحص تطبيقات',
 'أحمد محمد علي','محمود حسن علي','S9A-MANUAL',993,
 'عنوان صيدلية فحص التطبيقات الطويل','verified',
 extensions.st_setsrid(extensions.st_makepoint(31.2357,30.0444),4326)
   ::extensions.geography
);
insert into public.jobs(
 id,pharmacy_id,owner_id,title,description,target_role,employment_type,
 governorate_id,status,expires_at,created_at
)
select ('9a200000-0000-0000-0000-00000000000'||n)::uuid,
 '9a100000-0000-0000-0000-000000000001',
 '9a000000-0000-0000-0000-000000000001','Manual application job '||n,
 'A valid manual application happy path description','pharmacist','full_time',
 993,'open',now()+interval '7 days',now()-pg_catalog.make_interval(mins=>n)
from generate_series(1,4) as n;
insert into public.verification_requests(
 id,user_id,kind,document_type,status,registration_number,branch_id,
 claimed_expiry_date,upload_batch_id,challenge_code,challenge_expires_at,
 consented_at,submitted_at,submitted_full_name
) values(
 '9a300000-0000-0000-0000-000000000001',
 '9a000000-0000-0000-0000-000000000002','pharmacist','syndicate_card',
 'approved','S9A-MANUAL',1,(now() at time zone 'Africa/Cairo')::date+365,
 '9a400000-0000-0000-0000-000000000001','ABC239',now()+interval '1 day',
 now(),now(),'متقدم صيدلي يدوي'
);
insert into public.verified_credentials(
 user_id,kind,registration_number,branch_id,expires_on,verified_at,verified_by,request_id
) values(
 '9a000000-0000-0000-0000-000000000002','pharmacist','S9A-MANUAL',1,
 (now() at time zone 'Africa/Cairo')::date+365,now(),'9a000000-0000-0000-0000-000000000001',
 '9a300000-0000-0000-0000-000000000001'
);

-- Expected: one row containing 3, 7 days, 7, 20, and 24 hours.
select q.free_limit,q.free_window,q.free_window_days,q.hard_limit,q.hard_window
from private.application_quota_constants() as q;

-- Expected: one subscription UUID; this calls the operator-only function.
create temp table step9a_manual_subscription on commit drop as
select private.grant_subscription(
 '9a000000-0000-0000-0000-000000000002','basic_week',now()
) as subscription_id;

set local role authenticated;
set local "request.jwt.claims" to
 '{"sub":"9a000000-0000-0000-0000-000000000002","role":"authenticated"}';

-- Expected: identical entitlement rows from private implementation and wrapper.
select e.* from private.get_my_entitlements() as e;
select e.* from public.get_my_entitlements() as e;

-- Expected: two application UUIDs, using the private implementation and wrapper.
create temp table step9a_manual_applications(
 application_id uuid,source text
) on commit drop;
insert into step9a_manual_applications
select private.apply_to_job(
 '9a200000-0000-0000-0000-000000000001',true,null
),'private';
insert into step9a_manual_applications
select public.apply_to_job(
 '9a200000-0000-0000-0000-000000000002',true,null
),'public';

-- Expected: both applicant list calls return the two snapshot rows.
select a.* from private.my_applications() as a;
select a.* from public.my_applications() as a;

set local "request.jwt.claims" to
 '{"sub":"9a000000-0000-0000-0000-000000000001","role":"authenticated"}';

-- Expected: each owner list call returns one row and no applicant user ID/email.
select a.* from private.owner_list_applications(
 '9a200000-0000-0000-0000-000000000001') as a;
select a.* from public.owner_list_applications(
 '9a200000-0000-0000-0000-000000000002') as a;

-- Expected: first application becomes shortlisted then hired, exercising both
-- private and public status functions.
select private.owner_set_application_status(
 (select a.application_id from step9a_manual_applications as a
  where a.source='private'),'shortlisted');
select public.owner_set_application_status(
 (select a.application_id from step9a_manual_applications as a
  where a.source='private'),'hired');

set local "request.jwt.claims" to
 '{"sub":"9a000000-0000-0000-0000-000000000002","role":"authenticated"}';

-- Expected: public-created application becomes withdrawn through the private
-- function. A third application is created and withdrawn through the wrapper.
select private.withdraw_application(
 (select a.application_id from step9a_manual_applications as a
  where a.source='public'));
insert into step9a_manual_applications
select public.apply_to_job(
 '9a200000-0000-0000-0000-000000000003',true,null
),'public-withdraw';
select public.withdraw_application(
 (select a.application_id from step9a_manual_applications as a
  where a.source='public-withdraw'));

-- Expected: free_used is 3, free_remaining is 0, subscription_used is still 0,
-- and withdrawn/hired applications did not refund quota.
select e.* from public.get_my_entitlements() as e;
set local role postgres;
select s.id,s.applications_used,s.applications_limit,s.status
from public.subscriptions as s
where s.id=(select m.subscription_id from step9a_manual_subscription as m);

rollback;

-- MANUAL TWO-SESSION CONCURRENCY CHECK.
-- Prepare one verified applicant with exactly two in-window free applications,
-- no active subscription, and two distinct visible jobs. Then run the block
-- below in Session A and Session B with a different job UUID in each session.
-- Expected: Session B waits on the applicant profile while Session A is open.
-- After Session A commits, Session B re-counts and raises quota_exhausted. The
-- final query reports exactly three free applications, never four.
--
-- begin;
-- set local role authenticated;
-- set local "request.jwt.claims" to
--  '{"sub":"REPLACE_WITH_APPLICANT_UUID","role":"authenticated"}';
-- select public.apply_to_job('REPLACE_WITH_DISTINCT_JOB_UUID',true,null);
-- Session A: commit;
-- Session B: expect quota_exhausted, then rollback;
--
-- select count(*) from public.applications as a
-- where a.applicant_id='REPLACE_WITH_APPLICANT_UUID'::uuid
--   and a.quota_source='free'
--   and a.created_at>now()-interval '7 days';

-- Expected plan shape after representative data exists: applicant and job
-- pagination can use their descending keyset indexes, and free-window counts
-- can use idx_applications_applicant_quota_created. Planner choices on tiny
-- development tables may differ.
explain (costs off)
select a.id
from public.applications as a
where a.applicant_id='00000000-0000-0000-0000-000000000000'::uuid
  and a.quota_source='free'
  and a.created_at>now()-interval '7 days'
order by a.created_at desc,a.id desc
limit 20;
