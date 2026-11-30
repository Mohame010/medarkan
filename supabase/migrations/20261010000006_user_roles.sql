-- Table: public.user_roles
-- Purpose: Claimed roles (intern, pharmacist, pharmacy_owner) for users.
-- Note: Claimed roles grant no verified privileges. Verification happens in a later step.
-- Access: Authenticated users can view only their own roles. Direct write is revoked.
-- Mutations: Exclusively via add_my_role and remove_my_role RPCs.

create table public.user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('intern', 'pharmacist', 'pharmacy_owner')),
  created_at timestamptz not null default now(),
  constraint pk_user_roles primary key (user_id, role)
);

create index idx_user_roles_user_id on public.user_roles (user_id);

alter table public.user_roles enable row level security;

revoke all on public.user_roles from public;
revoke all on public.user_roles from anon;
revoke all on public.user_roles from authenticated;

grant select on public.user_roles to authenticated;

create policy user_roles_select_own on public.user_roles
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

-- Private RPC: add_my_role
create or replace function private.add_my_role(p_role text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid;
begin
  v_uid := (select auth.uid());
  if v_uid is null then
    raise exception 'unauthorized';
  end if;

  if p_role not in ('intern', 'pharmacist', 'pharmacy_owner') then
    raise exception 'invalid role: %', p_role;
  end if;

  insert into public.user_roles (user_id, role)
  values (v_uid, p_role)
  on conflict do nothing;
end;
$$;

-- Private RPC: remove_my_role
create or replace function private.remove_my_role(p_role text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid;
begin
  v_uid := (select auth.uid());
  if v_uid is null then
    raise exception 'unauthorized';
  end if;

  if p_role not in ('intern', 'pharmacist', 'pharmacy_owner') then
    raise exception 'invalid role: %', p_role;
  end if;

  delete from public.user_roles
  where user_id = v_uid
    and role = p_role;
end;
$$;

revoke all on function private.add_my_role(text) from public;
revoke all on function private.add_my_role(text) from anon;
grant execute on function private.add_my_role(text) to authenticated;

revoke all on function private.remove_my_role(text) from public;
revoke all on function private.remove_my_role(text) from anon;
grant execute on function private.remove_my_role(text) to authenticated;

-- Public wrappers (SECURITY INVOKER)
create or replace function public.add_my_role(role text)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.add_my_role(role);
$$;

create or replace function public.remove_my_role(role text)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.remove_my_role(role);
$$;

revoke all on function public.add_my_role(text) from public;
revoke all on function public.add_my_role(text) from anon;
grant execute on function public.add_my_role(text) to authenticated;

revoke all on function public.remove_my_role(text) from public;
revoke all on function public.remove_my_role(text) from anon;
grant execute on function public.remove_my_role(text) to authenticated;
