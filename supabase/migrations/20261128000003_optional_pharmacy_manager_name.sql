alter table public.pharmacies
  alter column manager_name drop not null;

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
  if v_uid is null then raise exception 'unauthorized'; end if;

  perform 1 from public.profiles where id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if exists (select 1 from public.user_roles where user_id = v_uid) then
    raise exception 'already_registered';
  end if;

  v_full_name := private.validate_personal_name(p_full_name);
  v_pharmacy_name := private.validate_pharmacy_name(p_pharmacy_name);
  v_license_holder_name := private.validate_personal_name(p_license_holder_name);
  v_manager_name := nullif(private.clean_text(p_manager_name), '');
  if v_manager_name is not null then
    v_manager_name := private.validate_personal_name(v_manager_name);
  end if;
  v_license_number := private.validate_license_number(p_license_number);
  v_address := private.validate_address(p_address);

  if not exists (
    select 1 from public.governorates
    where id = p_governorate_id and is_active = true
  ) then raise exception 'unknown_reference'; end if;

  update public.profiles
  set full_name = v_full_name, governorate_id = p_governorate_id
  where id = v_uid;
  get diagnostics v_rows_updated = row_count;
  if v_rows_updated <> 1 then raise exception 'profile_missing'; end if;

  insert into public.user_roles (user_id, role)
  values (v_uid, 'pharmacy_owner');

  insert into public.pharmacies (
    owner_id, name, license_holder_name, manager_name,
    license_number, governorate_id, address
  ) values (
    v_uid, v_pharmacy_name, v_license_holder_name, v_manager_name,
    v_license_number, p_governorate_id, v_address
  );
end;
$$;
