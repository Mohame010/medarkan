-- Schema: private
-- Purpose: Internal schema for security-sensitive functions and data.
-- Clients (anon, authenticated) have no direct access to objects in this schema unless explicitly granted.

create schema if not exists private;

revoke all on schema private from public;
revoke all on schema private from anon;
revoke all on schema private from authenticated;

grant usage on schema private to authenticated;

-- Helper trigger function to update updated_at timestamp columns
create or replace function private.set_updated_at()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

revoke all on function private.set_updated_at() from public;
revoke all on function private.set_updated_at() from anon;
grant execute on function private.set_updated_at() to authenticated;
