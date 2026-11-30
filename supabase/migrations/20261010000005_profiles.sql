-- Table: public.profiles
-- Purpose: User profile information. No phone or email stored here (retained in auth.users).
-- Access: Authenticated users can view and update only their own profile.
-- Writes: Clients can update full_name, governorate_id, and preferred_locale only. Inserts handled via trigger on auth.users.

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  governorate_id smallint references public.governorates(id),
  preferred_locale text not null default 'ar' check (preferred_locale in ('ar', 'en')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index idx_profiles_governorate_id on public.profiles (governorate_id);

alter table public.profiles enable row level security;

revoke all on public.profiles from public;
revoke all on public.profiles from anon;
revoke all on public.profiles from authenticated;

-- Column-level grants: client cannot touch id, created_at, or updated_at directly
grant select (id, full_name, governorate_id, preferred_locale, created_at, updated_at)
  on public.profiles to authenticated;

grant update (full_name, governorate_id, preferred_locale)
  on public.profiles to authenticated;

create policy profiles_select_own on public.profiles
  for select
  to authenticated
  using ((select auth.uid()) = id);

create policy profiles_update_own on public.profiles
  for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- Trigger: auto-update updated_at on profile modification
create trigger set_profiles_updated_at
  before update on public.profiles
  for each row execute function private.set_updated_at();

-- Function and trigger: auto-create profile row on signup
create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id)
  values (new.id)
  on conflict (id) do nothing;
  return new;
end;
$$;

revoke all on function private.handle_new_user() from public;
revoke all on function private.handle_new_user() from anon;
revoke all on function private.handle_new_user() from authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();
