-- Migration: 20261012000001_profiles_verification_status.sql
-- Purpose: Add verification_status column to profiles, column-level select grant,
-- and trigger to prevent changing full_name when pending or verified.

alter table public.profiles
  add column verification_status text not null default 'unverified'
    check (verification_status in ('unverified', 'pending', 'verified', 'rejected'));

-- Update column-level select grants for authenticated users
grant select (verification_status) on public.profiles to authenticated;

-- Trigger function: block changes to profiles.full_name when verification_status is pending or verified.
-- Executes as invoker (not SECURITY DEFINER) so current_user reflects the caller.
-- Client callers (authenticated, anon) are blocked.
-- Owner/service callers (postgres) and SECURITY DEFINER functions run as postgres and bypass the lock.
create or replace function private.check_profile_name_lock()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if current_user in ('authenticated', 'anon') then
    if old.verification_status in ('pending', 'verified')
       and new.full_name is distinct from old.full_name then
      raise exception 'name_locked_under_verification';
    end if;
  end if;
  return new;
end;
$$;

revoke all on function private.check_profile_name_lock() from public;
revoke all on function private.check_profile_name_lock() from anon;
grant execute on function private.check_profile_name_lock() to authenticated;

create trigger check_profiles_name_lock
  before update of full_name on public.profiles
  for each row execute function private.check_profile_name_lock();
