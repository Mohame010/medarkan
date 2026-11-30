-- Allows the registration form to reject an already-registered phone before
-- sending an OTP. Only completed registrations (users with a role) count.

create or replace function public.is_phone_registered(p_phone text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from auth.users as u
    inner join public.user_roles as ur on ur.user_id = u.id
    where u.phone = p_phone
  );
$$;

revoke all on function public.is_phone_registered(text) from public;
grant execute on function public.is_phone_registered(text) to anon, authenticated;
