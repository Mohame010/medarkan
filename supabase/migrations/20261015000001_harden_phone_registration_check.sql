-- Keep registration eligibility aligned with register_practitioner and
-- register_pharmacy_owner, while comparing Egyptian phone numbers in one
-- canonical E.164 form. This runs before Auth creates a session or sends OTP.

create or replace function private.normalize_egyptian_phone(p_phone text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_digits text;
  v_normalized text;
begin
  if p_phone is null then
    return null;
  end if;

  v_digits := translate(
    p_phone,
    '٠١٢٣٤٥٦٧٨٩۰۱۲۳۴۵۶۷۸۹',
    '01234567890123456789'
  );
  v_digits := regexp_replace(v_digits, '[^0-9]', '', 'g');

  if v_digits ~ '^0020(10|11|12|15)[0-9]{8}$' then
    v_normalized := '+' || substring(v_digits from 3);
  elsif v_digits ~ '^20(10|11|12|15)[0-9]{8}$' then
    v_normalized := '+' || v_digits;
  elsif v_digits ~ '^0(10|11|12|15)[0-9]{8}$' then
    v_normalized := '+20' || substring(v_digits from 2);
  elsif v_digits ~ '^(10|11|12|15)[0-9]{8}$' then
    v_normalized := '+20' || v_digits;
  else
    return null;
  end if;

  return v_normalized;
end;
$$;

revoke all on function private.normalize_egyptian_phone(text) from public;
revoke all on function private.normalize_egyptian_phone(text) from anon;
revoke all on function private.normalize_egyptian_phone(text) from authenticated;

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
    where private.normalize_egyptian_phone(u.phone) =
          private.normalize_egyptian_phone(p_phone)
      and exists (
        select 1
        from public.user_roles as ur
        where ur.user_id = u.id
      )
  );
$$;

revoke all on function public.is_phone_registered(text) from public;
grant execute on function public.is_phone_registered(text) to anon, authenticated;

comment on function public.is_phone_registered(text) is
  'True when the normalized phone belongs to a user with any completed role registration.';
