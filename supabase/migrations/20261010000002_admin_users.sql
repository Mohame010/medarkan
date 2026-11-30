-- Table: public.admin_users
-- Purpose: Registry of administrative users.
-- Access: No direct client access. Read only by internal security functions.

create table public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;

revoke all on public.admin_users from public;
revoke all on public.admin_users from anon;
revoke all on public.admin_users from authenticated;

-- Function: private.is_verification_admin()
-- Purpose: Checks whether the calling authenticated user is an admin with AAL2 (MFA).
-- Note: Admin MFA enrollment happens in a later step. No MFA setup is configured in this migration.
create or replace function private.is_verification_admin()
returns boolean
language sql
security definer
stable
set search_path = ''
as $$
  select exists (
    select 1
    from public.admin_users
    where user_id = (select auth.uid())
  )
  and (
    coalesce((select auth.jwt() ->> 'aal'), '') = 'aal2'
  );
$$;

revoke all on function private.is_verification_admin() from public;
revoke all on function private.is_verification_admin() from anon;
grant execute on function private.is_verification_admin() to authenticated;
