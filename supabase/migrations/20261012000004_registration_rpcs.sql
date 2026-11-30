-- Migration: 20261012000004_registration_rpcs.sql
-- Purpose: Registration RPCs for practitioners (intern, pharmacist) and pharmacy owners.
-- Pattern: Logic in private schema (SECURITY DEFINER, search_path = ''), thin public wrapper (SECURITY INVOKER).
-- Exception messages: Exact stable error codes with no extra text.

-- Helper function: clean text (strip zero-width and bidi marks, normalize digits, collapse whitespace)
create or replace function private.clean_text(p_text text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_cleaned text;
begin
  if p_text is null then
    return null;
  end if;

  -- 1. Strip zero-width and bidi control characters:
  -- U+200B..U+200F (zero-width space/marks), U+202A..U+202E (directional embeddings), U+FEFF (BOM)
  v_cleaned := regexp_replace(p_text, E'[\u200B-\u200F\u202A-\u202E\uFEFF]', '', 'g');

  -- 2. Convert Arabic-Indic and Eastern Arabic-Indic digits to ASCII (0-9)
  v_cleaned := translate(v_cleaned, '٠١٢٣٤٥٦٧٨٩۰۱۲۳۴۵۶۷۸۹', '01234567890123456789');

  -- 3. Trim and collapse whitespace
  v_cleaned := btrim(regexp_replace(v_cleaned, '\s+', ' ', 'g'));

  return v_cleaned;
end;
$$;

revoke all on function private.clean_text(text) from public;
revoke all on function private.clean_text(text) from anon;
revoke all on function private.clean_text(text) from authenticated;

-- Helper function: validate personal names (3+ words, letters/space/dot/apostrophe/hyphen only, no digits/symbols)
create or replace function private.validate_personal_name(p_name text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_cleaned text;
begin
  v_cleaned := private.clean_text(p_name);

  if v_cleaned is null
     or char_length(v_cleaned) < 5
     or char_length(v_cleaned) > 150
     or cardinality(string_to_array(v_cleaned, ' ')) < 3
     or v_cleaned !~ E'^[a-zA-Z\u0621-\u065F\u0670-\u06D5 .''-]+$'
     or v_cleaned ~ '[0-9]' then
    raise exception 'invalid_name';
  end if;

  return v_cleaned;
end;
$$;

revoke all on function private.validate_personal_name(text) from public;
revoke all on function private.validate_personal_name(text) from anon;
revoke all on function private.validate_personal_name(text) from authenticated;

-- Helper function: validate pharmacy names (letters/digits, length 2..150, no control characters)
create or replace function private.validate_pharmacy_name(p_name text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_cleaned text;
begin
  v_cleaned := private.clean_text(p_name);

  if v_cleaned is null
     or char_length(v_cleaned) < 2
     or char_length(v_cleaned) > 150
     or v_cleaned ~ E'[\u0000-\u001F\u007F-\u009F]'
     or v_cleaned !~ E'[a-zA-Z0-9\u0621-\u065F\u0670-\u06D5]' then
    raise exception 'invalid_name';
  end if;

  return v_cleaned;
end;
$$;

revoke all on function private.validate_pharmacy_name(text) from public;
revoke all on function private.validate_pharmacy_name(text) from anon;
revoke all on function private.validate_pharmacy_name(text) from authenticated;

-- Helper function: validate license numbers (letters, digits, '/', '-' only, length 2..50)
create or replace function private.validate_license_number(p_license text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_cleaned text;
begin
  if p_license is null then
    raise exception 'invalid_license';
  end if;

  -- Strip zero-width/bidi control characters
  v_cleaned := regexp_replace(p_license, E'[\u200B-\u200F\u202A-\u202E\uFEFF]', '', 'g');

  -- Convert Arabic-Indic digits to ASCII
  v_cleaned := translate(v_cleaned, '٠١٢٣٤٥٦٧٨٩۰۱۲۳۴۵۶۷۸۹', '01234567890123456789');

  -- Uppercase and remove all internal whitespace
  v_cleaned := upper(regexp_replace(v_cleaned, '\s+', '', 'g'));

  if char_length(v_cleaned) < 2
     or char_length(v_cleaned) > 50
     or v_cleaned !~ E'^[a-zA-Z0-9\u0621-\u065F\u0670-\u06D5/-]+$' then
    raise exception 'invalid_license';
  end if;

  return v_cleaned;
end;
$$;

revoke all on function private.validate_license_number(text) from public;
revoke all on function private.validate_license_number(text) from anon;
revoke all on function private.validate_license_number(text) from authenticated;

-- Helper function: validate addresses (length 10..300, no control characters)
create or replace function private.validate_address(p_address text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_cleaned text;
begin
  v_cleaned := private.clean_text(p_address);

  if v_cleaned is null
     or char_length(v_cleaned) < 10
     or char_length(v_cleaned) > 300
     or v_cleaned ~ E'[\u0000-\u001F\u007F-\u009F]' then
    raise exception 'invalid_address';
  end if;

  return v_cleaned;
end;
$$;

revoke all on function private.validate_address(text) from public;
revoke all on function private.validate_address(text) from anon;
revoke all on function private.validate_address(text) from authenticated;

-- Private RPC: register_practitioner
create or replace function private.register_practitioner(
  p_role text,
  p_full_name text,
  p_governorate_id smallint,
  p_university_id smallint,
  p_graduation_year smallint
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid;
  v_full_name text;
  v_current_year smallint;
  v_rows_updated integer;
begin
  v_uid := (select auth.uid());
  if v_uid is null then
    raise exception 'unauthorized';
  end if;

  -- 1. Lock profile row for update; verify profile exists
  perform 1 from public.profiles where id = v_uid for update;
  if not found then
    raise exception 'profile_missing';
  end if;

  -- 2. Verify user does not already have ANY role
  if exists (select 1 from public.user_roles where user_id = v_uid) then
    raise exception 'already_registered';
  end if;

  -- 3. Validate role
  if p_role not in ('intern', 'pharmacist') then
    raise exception 'invalid_role';
  end if;

  -- 4. Validate full_name
  v_full_name := private.validate_personal_name(p_full_name);

  -- 5. Validate lookup references (must exist and be active)
  if not exists (
    select 1 from public.governorates
    where id = p_governorate_id and is_active = true
  ) then
    raise exception 'unknown_reference';
  end if;

  if not exists (
    select 1 from public.universities
    where id = p_university_id and is_active = true
  ) then
    raise exception 'unknown_reference';
  end if;

  -- 6. Validate graduation year in Africa/Cairo time
  v_current_year := extract(year from (now() at time zone 'Africa/Cairo'))::smallint;

  if p_role = 'pharmacist' then
    if p_graduation_year < 1960 or p_graduation_year > v_current_year then
      raise exception 'invalid_year';
    end if;
  elsif p_role = 'intern' then
    if p_graduation_year < (v_current_year - 1) or p_graduation_year > (v_current_year + 2) then
      raise exception 'invalid_year';
    end if;
  end if;

  -- 7. Update profiles and verify exactly 1 row updated
  update public.profiles
  set full_name = v_full_name,
      governorate_id = p_governorate_id
  where id = v_uid;

  get diagnostics v_rows_updated = row_count;
  if v_rows_updated <> 1 then
    raise exception 'profile_missing';
  end if;

  -- 8. Insert role into user_roles
  insert into public.user_roles (user_id, role)
  values (v_uid, p_role);

  -- 9. Insert practitioner details
  insert into public.practitioner_details (user_id, university_id, graduation_year)
  values (v_uid, p_university_id, p_graduation_year);
end;
$$;

revoke all on function private.register_practitioner(text, text, smallint, smallint, smallint) from public;
revoke all on function private.register_practitioner(text, text, smallint, smallint, smallint) from anon;
grant execute on function private.register_practitioner(text, text, smallint, smallint, smallint) to authenticated;

-- Public wrapper: register_practitioner (SECURITY INVOKER)
create or replace function public.register_practitioner(
  p_role text,
  p_full_name text,
  p_governorate_id smallint,
  p_university_id smallint,
  p_graduation_year smallint
)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.register_practitioner(
    p_role,
    p_full_name,
    p_governorate_id,
    p_university_id,
    p_graduation_year
  );
$$;

revoke all on function public.register_practitioner(text, text, smallint, smallint, smallint) from public;
revoke all on function public.register_practitioner(text, text, smallint, smallint, smallint) from anon;
grant execute on function public.register_practitioner(text, text, smallint, smallint, smallint) to authenticated;

-- Private RPC: register_pharmacy_owner
create or replace function private.register_pharmacy_owner(
  p_full_name text,
  p_pharmacy_name text,
  p_license_holder_name text,
  p_manager_name text,
  p_license_number text,
  p_governorate_id smallint,
  p_address text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid;
  v_full_name text;
  v_pharmacy_name text;
  v_license_holder_name text;
  v_manager_name text;
  v_license_number text;
  v_address text;
  v_rows_updated integer;
begin
  v_uid := (select auth.uid());
  if v_uid is null then
    raise exception 'unauthorized';
  end if;

  -- 1. Lock profile row for update; verify profile exists
  perform 1 from public.profiles where id = v_uid for update;
  if not found then
    raise exception 'profile_missing';
  end if;

  -- 2. Verify user does not already have ANY role
  if exists (select 1 from public.user_roles where user_id = v_uid) then
    raise exception 'already_registered';
  end if;

  -- 3. Validate names
  v_full_name := private.validate_personal_name(p_full_name);
  v_pharmacy_name := private.validate_pharmacy_name(p_pharmacy_name);
  v_license_holder_name := private.validate_personal_name(p_license_holder_name);
  v_manager_name := private.validate_personal_name(p_manager_name);

  -- 4. Validate license number
  v_license_number := private.validate_license_number(p_license_number);

  -- 5. Validate address
  v_address := private.validate_address(p_address);

  -- 6. Validate governorate reference (must exist and be active)
  if not exists (
    select 1 from public.governorates
    where id = p_governorate_id and is_active = true
  ) then
    raise exception 'unknown_reference';
  end if;

  -- 7. Update profiles and verify exactly 1 row updated
  update public.profiles
  set full_name = v_full_name,
      governorate_id = p_governorate_id
  where id = v_uid;

  get diagnostics v_rows_updated = row_count;
  if v_rows_updated <> 1 then
    raise exception 'profile_missing';
  end if;

  -- 8. Insert role into user_roles
  insert into public.user_roles (user_id, role)
  values (v_uid, 'pharmacy_owner');

  -- 9. Insert pharmacy record
  insert into public.pharmacies (
    owner_id,
    name,
    license_holder_name,
    manager_name,
    license_number,
    governorate_id,
    address
  ) values (
    v_uid,
    v_pharmacy_name,
    v_license_holder_name,
    v_manager_name,
    v_license_number,
    p_governorate_id,
    v_address
  );
end;
$$;

revoke all on function private.register_pharmacy_owner(text, text, text, text, text, smallint, text) from public;
revoke all on function private.register_pharmacy_owner(text, text, text, text, text, smallint, text) from anon;
grant execute on function private.register_pharmacy_owner(text, text, text, text, text, smallint, text) to authenticated;

-- Public wrapper: register_pharmacy_owner (SECURITY INVOKER)
create or replace function public.register_pharmacy_owner(
  p_full_name text,
  p_pharmacy_name text,
  p_license_holder_name text,
  p_manager_name text,
  p_license_number text,
  p_governorate_id smallint,
  p_address text
)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.register_pharmacy_owner(
    p_full_name,
    p_pharmacy_name,
    p_license_holder_name,
    p_manager_name,
    p_license_number,
    p_governorate_id,
    p_address
  );
$$;

revoke all on function public.register_pharmacy_owner(text, text, text, text, text, smallint, text) from public;
revoke all on function public.register_pharmacy_owner(text, text, text, text, text, smallint, text) from anon;
grant execute on function public.register_pharmacy_owner(text, text, text, text, text, smallint, text) to authenticated;
