-- Step 11a manual checks for a disposable development project only.
-- Do not use production accounts. Replace placeholders with disposable UUIDs.

-- Confirm every direct FK to auth.users and its delete action.
select n.nspname as schema_name, c.relname as table_name,
  con.conname as constraint_name,
  case con.confdeltype when 'a' then 'no_action' when 'r' then 'restrict'
    when 'c' then 'cascade' when 'n' then 'set_null'
    when 'd' then 'set_default' end as on_delete
from pg_catalog.pg_constraint as con
join pg_catalog.pg_class as c on c.oid = con.conrelid
join pg_catalog.pg_namespace as n on n.oid = c.relnamespace
where con.contype = 'f'
  and con.confrelid = 'auth.users'::pg_catalog.regclass
order by n.nspname, c.relname, con.conname;

-- Confirm the privileged interfaces are service-only.
select
  has_function_privilege('anon',
    'public.reserve_account_deletion(uuid,uuid,timestamptz,text)', 'execute')
    as anon_can_reserve,
  has_function_privilege('authenticated',
    'public.reserve_account_deletion(uuid,uuid,timestamptz,text)', 'execute')
    as authenticated_can_reserve,
  has_function_privilege('service_role',
    'public.reserve_account_deletion(uuid,uuid,timestamptz,text)', 'execute')
    as service_can_reserve,
  has_function_privilege('authenticated',
    'public.list_account_storage_objects(uuid,text,integer)', 'execute')
    as authenticated_can_list_storage,
  has_function_privilege('service_role',
    'public.list_account_storage_objects(uuid,text,integer)', 'execute')
    as service_can_list_storage;

-- Before deletion, replace only these placeholders and record counts.
select 'profiles' as resource, count(*) as deleting_user_rows
from public.profiles where id = 'REPLACE_WITH_DELETING_USER_UUID'::uuid
union all select 'roles', count(*) from public.user_roles
where user_id = 'REPLACE_WITH_DELETING_USER_UUID'::uuid
union all select 'pharmacies', count(*) from public.pharmacies
where owner_id = 'REPLACE_WITH_DELETING_USER_UUID'::uuid
union all select 'jobs', count(*) from public.jobs
where owner_id = 'REPLACE_WITH_DELETING_USER_UUID'::uuid
union all select 'applications_as_applicant', count(*) from public.applications
where applicant_id = 'REPLACE_WITH_DELETING_USER_UUID'::uuid
union all select 'applications_as_owner', count(*) from public.applications
where owner_id = 'REPLACE_WITH_DELETING_USER_UUID'::uuid
union all select 'subscriptions', count(*) from public.subscriptions
where user_id = 'REPLACE_WITH_DELETING_USER_UUID'::uuid
union all select 'device_tokens', count(*) from public.device_tokens
where user_id = 'REPLACE_WITH_DELETING_USER_UUID'::uuid
union all select 'notifications', count(*) from public.notifications
where user_id = 'REPLACE_WITH_DELETING_USER_UUID'::uuid;

select count(*) as other_user_profile_must_remain
from public.profiles where id = 'REPLACE_WITH_OTHER_USER_UUID'::uuid;

-- Confirm the canonical Storage prefix before invoking the Function.
select name, owner_id
from storage.objects
where bucket_id = 'pharmacist-verification'
  and name like 'REPLACE_WITH_DELETING_USER_UUID/%'
order by name;

-- Invoke delete-account only from the disposable dev build after a fresh OTP
-- sign-in. Never paste an access token into SQL, source files or logs.
-- Expected body: {"confirmation":"DELETE_MY_ACCOUNT"}

-- After success, every count below must be zero.
select
  (select count(*) from auth.users
   where id = 'REPLACE_WITH_DELETING_USER_UUID'::uuid) as auth_users,
  (select count(*) from auth.sessions
   where user_id = 'REPLACE_WITH_DELETING_USER_UUID'::uuid) as auth_sessions,
  (select count(*) from auth.identities
   where user_id = 'REPLACE_WITH_DELETING_USER_UUID'::uuid) as auth_identities,
  (select count(*) from storage.objects
   where bucket_id = 'pharmacist-verification'
     and name like 'REPLACE_WITH_DELETING_USER_UUID/%') as storage_objects,
  (select count(*) from public.profiles
   where id = 'REPLACE_WITH_DELETING_USER_UUID'::uuid) as profiles,
  (select count(*) from public.device_tokens
   where user_id = 'REPLACE_WITH_DELETING_USER_UUID'::uuid) as device_tokens;

-- Inspect provider-managed Auth foreign keys, including MFA tables, and verify
-- that none retain the disposable deleted user.
select n.nspname, c.relname, con.conname, con.confdeltype
from pg_catalog.pg_constraint as con
join pg_catalog.pg_class as c on c.oid = con.conrelid
join pg_catalog.pg_namespace as n on n.oid = c.relnamespace
where con.contype = 'f' and n.nspname = 'auth'
  and con.confrelid = 'auth.users'::pg_catalog.regclass
order by c.relname, con.conname;

-- Confirm the unrelated account remains.
select
  exists(select 1 from auth.users
    where id = 'REPLACE_WITH_OTHER_USER_UUID'::uuid) as auth_user_remains,
  exists(select 1 from public.profiles
    where id = 'REPLACE_WITH_OTHER_USER_UUID'::uuid) as profile_remains;

-- Use the access token captured before deletion only in a disposable API
-- client. Confirm it cannot apply, publish, review, register a device token,
-- update notification preferences or read verification files. Authenticated
-- browse data may remain readable until the JWT expires.

-- If the success response is lost, call Auth getUser with the old token. A
-- missing user means Step 11b must clear local session and native FCM state.

