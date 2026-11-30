-- Used by the pre-login email flow. Registration is still completed only
-- after OTP verification and role registration.
create or replace function public.is_email_registered(p_email text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from auth.users as u
    where lower(trim(u.email)) = lower(trim(p_email))
      and exists (
        select 1 from public.user_roles as ur where ur.user_id = u.id
      )
  );
$$;

revoke all on function public.is_email_registered(text) from public;
grant execute on function public.is_email_registered(text) to anon, authenticated;
