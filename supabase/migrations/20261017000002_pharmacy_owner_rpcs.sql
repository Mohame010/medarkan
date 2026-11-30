-- Step 7a owner RPCs. Mutation lock order: profile, pharmacy, request.

create function private.add_pharmacy(
  p_name text, p_license_holder_name text, p_manager_name text,
  p_license_number text, p_governorate_id smallint, p_address text
) returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_id uuid;
  v_name text; v_holder text; v_manager text; v_license text; v_address text;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists (select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role = 'pharmacy_owner') then
    raise exception 'wrong_role';
  end if;
  if (select count(*) from public.pharmacies p where p.owner_id = v_uid) >= 10 then
    raise exception 'too_many_pharmacies';
  end if;
  v_name := private.validate_pharmacy_name(p_name);
  v_holder := private.validate_personal_name(p_license_holder_name);
  v_manager := private.validate_personal_name(p_manager_name);
  v_license := private.validate_license_number(p_license_number);
  v_address := private.validate_address(p_address);
  if not exists (select 1 from public.governorates g
    where g.id = p_governorate_id and g.is_active) then
    raise exception 'unknown_reference';
  end if;
  begin
    insert into public.pharmacies as p (
      owner_id, name, license_holder_name, manager_name, license_number,
      governorate_id, address, status
    ) values (
      v_uid, v_name, v_holder, v_manager, v_license,
      p_governorate_id, v_address, 'unverified'
    ) returning p.id into v_id;
  exception when unique_violation then
    raise exception 'duplicate_pharmacy';
  end;
  return v_id;
end;
$$;
revoke all on function private.add_pharmacy(text,text,text,text,smallint,text)
  from public, anon, authenticated;
grant execute on function private.add_pharmacy(text,text,text,text,smallint,text)
  to authenticated;
create function public.add_pharmacy(
  p_name text, p_license_holder_name text, p_manager_name text,
  p_license_number text, p_governorate_id smallint, p_address text
) returns uuid language sql security invoker set search_path = '' as $$
  select private.add_pharmacy(p_name, p_license_holder_name, p_manager_name,
    p_license_number, p_governorate_id, p_address);
$$;
revoke all on function public.add_pharmacy(text,text,text,text,smallint,text)
  from public, anon;
grant execute on function public.add_pharmacy(text,text,text,text,smallint,text)
  to authenticated;

create function private.update_pharmacy_details(
  p_pharmacy_id uuid, p_name text, p_license_holder_name text,
  p_manager_name text, p_license_number text, p_governorate_id smallint,
  p_address text
) returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_pharmacy public.pharmacies%rowtype;
  v_name text; v_holder text; v_manager text; v_license text; v_address text;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  select p.* into v_pharmacy from public.pharmacies p
    where p.id = p_pharmacy_id for update;
  if not found or v_pharmacy.owner_id <> v_uid then
    raise exception 'pharmacy_not_found';
  end if;
  if v_pharmacy.status not in ('unverified', 'rejected') or exists (
    select 1 from public.pharmacy_verification_requests r
    where r.pharmacy_id = p_pharmacy_id and r.status = 'pending'
  ) then raise exception 'pharmacy_locked'; end if;
  v_name := private.validate_pharmacy_name(p_name);
  v_holder := private.validate_personal_name(p_license_holder_name);
  v_manager := private.validate_personal_name(p_manager_name);
  v_license := private.validate_license_number(p_license_number);
  v_address := private.validate_address(p_address);
  if not exists (select 1 from public.governorates g
    where g.id = p_governorate_id and g.is_active) then
    raise exception 'unknown_reference';
  end if;
  begin
    update public.pharmacies as p set name = v_name,
      license_holder_name = v_holder, manager_name = v_manager,
      license_number = v_license, governorate_id = p_governorate_id,
      address = v_address,
      status = case when p.status = 'rejected' then 'unverified' else p.status end
    where p.id = p_pharmacy_id;
  exception when unique_violation then
    raise exception 'duplicate_pharmacy';
  end;
end;
$$;
revoke all on function private.update_pharmacy_details(uuid,text,text,text,text,smallint,text)
  from public, anon, authenticated;
grant execute on function private.update_pharmacy_details(uuid,text,text,text,text,smallint,text)
  to authenticated;
create function public.update_pharmacy_details(
  p_pharmacy_id uuid, p_name text, p_license_holder_name text,
  p_manager_name text, p_license_number text, p_governorate_id smallint,
  p_address text
) returns void language sql security invoker set search_path = '' as $$
  select private.update_pharmacy_details(p_pharmacy_id, p_name,
    p_license_holder_name, p_manager_name, p_license_number,
    p_governorate_id, p_address);
$$;
revoke all on function public.update_pharmacy_details(uuid,text,text,text,text,smallint,text)
  from public, anon;
grant execute on function public.update_pharmacy_details(uuid,text,text,text,text,smallint,text)
  to authenticated;

create function private.start_pharmacy_verification(
  p_pharmacy_id uuid, p_applicant_relation text, p_applicant_id_type text,
  p_applicant_full_name text, p_consent boolean, p_renew boolean default false
) returns table (
  request_id uuid, challenge_code text, challenge_expires_at timestamptz,
  upload_batch_id uuid
) language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_profile public.profiles%rowtype;
  v_pharmacy public.pharmacies%rowtype;
  v_request public.pharmacy_verification_requests%rowtype;
  v_has_request boolean := false;
  v_name text; v_code text; v_batch uuid; v_expires timestamptz;
  v_now timestamptz := now();
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select p.* into v_profile from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  select p.* into v_pharmacy from public.pharmacies p
    where p.id = p_pharmacy_id for update;
  if not found or v_pharmacy.owner_id <> v_uid then
    raise exception 'pharmacy_not_found';
  end if;
  if not exists (select 1 from public.user_roles ur
    where ur.user_id = v_uid and ur.role = 'pharmacy_owner') then
    raise exception 'wrong_role';
  end if;
  if p_consent is distinct from true then raise exception 'consent_required'; end if;
  if v_pharmacy.status = 'verified' then raise exception 'already_verified'; end if;
  if p_applicant_relation is null or p_applicant_relation not in
    ('license_holder', 'manager', 'lessee_partner') then
    raise exception 'invalid_applicant_relation';
  end if;
  if p_applicant_id_type is null or p_applicant_id_type not in
    ('syndicate_card', 'national_id') then raise exception 'invalid_id_type'; end if;
  v_name := private.validate_personal_name(p_applicant_full_name);
  select r.* into v_request from public.pharmacy_verification_requests r
    where r.pharmacy_id = p_pharmacy_id
      and r.status in ('draft', 'pending', 'needs_resubmission')
    for update;
  v_has_request := found;
  if v_has_request and v_request.status = 'pending' then
    raise exception 'request_pending';
  end if;
  if v_has_request and v_request.status = 'draft'
     and v_request.challenge_expires_at > v_now and p_renew is false then
    return query select v_request.id, v_request.challenge_code,
      v_request.challenge_expires_at, v_request.upload_batch_id;
    return;
  end if;
  if v_profile.verification_attempt_window_started_at is null or
     v_now >= v_profile.verification_attempt_window_started_at + interval '24 hours' then
    v_profile.verification_attempt_window_started_at := v_now;
    v_profile.verification_attempt_count := 0;
  end if;
  if v_profile.verification_attempt_count >= 5 then
    raise exception 'too_many_attempts';
  end if;
  v_code := private.verification_challenge_code();
  v_batch := extensions.gen_random_uuid();
  v_expires := v_now + interval '30 minutes';
  update public.profiles as p set
    verification_attempt_window_started_at = v_profile.verification_attempt_window_started_at,
    verification_attempt_count = v_profile.verification_attempt_count + 1
    where p.id = v_uid;
  if v_has_request then
    update public.pharmacy_verification_requests as r set
      user_id = v_uid, applicant_relation = p_applicant_relation,
      applicant_id_type = p_applicant_id_type, applicant_full_name = v_name,
      status = 'draft', upload_batch_id = v_batch, challenge_code = v_code,
      challenge_expires_at = v_expires, consented_at = v_now,
      submitted_at = null, submitted_data = null, claimed_by = null,
      claimed_at = null, reviewed_by = null, reviewed_at = null,
      reason_code = null, files_deleted_at = null
    where r.id = v_request.id
    returning r.id, r.challenge_code, r.challenge_expires_at, r.upload_batch_id
      into request_id, challenge_code, challenge_expires_at, upload_batch_id;
  else
    insert into public.pharmacy_verification_requests as r (
      pharmacy_id, user_id, applicant_relation, applicant_id_type,
      applicant_full_name, upload_batch_id, challenge_code,
      challenge_expires_at, consented_at
    ) values (
      p_pharmacy_id, v_uid, p_applicant_relation, p_applicant_id_type,
      v_name, v_batch, v_code, v_expires, v_now
    ) returning r.id, r.challenge_code, r.challenge_expires_at, r.upload_batch_id
      into request_id, challenge_code, challenge_expires_at, upload_batch_id;
  end if;
  return next;
end;
$$;
revoke all on function private.start_pharmacy_verification(uuid,text,text,text,boolean,boolean)
  from public, anon, authenticated;
grant execute on function private.start_pharmacy_verification(uuid,text,text,text,boolean,boolean)
  to authenticated;
create function public.start_pharmacy_verification(
  p_pharmacy_id uuid, p_applicant_relation text, p_applicant_id_type text,
  p_applicant_full_name text, p_consent boolean, p_renew boolean default false
) returns table (
  request_id uuid, challenge_code text, challenge_expires_at timestamptz,
  upload_batch_id uuid
) language sql security invoker set search_path = '' as $$
  select r.request_id, r.challenge_code, r.challenge_expires_at, r.upload_batch_id
  from private.start_pharmacy_verification(p_pharmacy_id, p_applicant_relation,
    p_applicant_id_type, p_applicant_full_name, p_consent, p_renew) as r;
$$;
revoke all on function public.start_pharmacy_verification(uuid,text,text,text,boolean,boolean)
  from public, anon;
grant execute on function public.start_pharmacy_verification(uuid,text,text,text,boolean,boolean)
  to authenticated;

create function private.submit_pharmacy_verification(p_request_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_pharmacy_id uuid;
  v_request public.pharmacy_verification_requests%rowtype;
  v_pharmacy public.pharmacies%rowtype;
  v_required text[];
  v_slot text;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  -- Discover without locking, then acquire every row in the global order.
  select r.pharmacy_id into v_pharmacy_id
    from public.pharmacy_verification_requests r
    where r.id = p_request_id;
  if not found then raise exception 'request_not_found'; end if;
  perform 1 from public.profiles p where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  select p.* into v_pharmacy from public.pharmacies p
    where p.id = v_pharmacy_id for update;
  if not found or v_pharmacy.owner_id <> v_uid then
    raise exception 'pharmacy_not_found';
  end if;
  select r.* into v_request from public.pharmacy_verification_requests r
    where r.id = p_request_id for update;
  if not found or v_request.pharmacy_id <> v_pharmacy_id
     or v_request.user_id <> v_uid then
    raise exception 'request_not_found';
  end if;
  if v_request.status <> 'draft' then raise exception 'invalid_state'; end if;
  if v_request.challenge_expires_at <= now() then raise exception 'challenge_expired'; end if;
  v_required := array['id-front.jpg','id-back.jpg','license.jpg','facade.jpg'];
  if v_request.applicant_relation = 'lessee_partner' then
    v_required := v_required || 'authorization.jpg';
  end if;
  foreach v_slot in array v_required loop
    if not exists (select 1 from storage.objects o
      where o.bucket_id = 'pharmacist-verification'
        and o.name = v_uid::text || '/' || v_request.upload_batch_id::text || '/' || v_slot
        and o.owner_id = v_uid::text
        and (o.metadata is null or o.metadata ->> 'mimetype' = 'image/jpeg')) then
      raise exception 'missing_files';
    end if;
  end loop;
  update public.pharmacy_verification_requests as r set status = 'pending',
    submitted_at = now(), submitted_data = jsonb_build_object(
      'pharmacy_name', v_pharmacy.name,
      'license_holder_name', v_pharmacy.license_holder_name,
      'manager_name', v_pharmacy.manager_name,
      'license_number', v_pharmacy.license_number,
      'governorate_id', v_pharmacy.governorate_id,
      'address', v_pharmacy.address,
      'applicant_full_name', v_request.applicant_full_name
    ) where r.id = p_request_id;
  update public.pharmacies as p set status = 'pending' where p.id = v_pharmacy_id;
  update public.profiles as p set verification_status = 'pending'
    where p.id = v_uid and p.verification_status in ('unverified', 'rejected');
end;
$$;
revoke all on function private.submit_pharmacy_verification(uuid)
  from public, anon, authenticated;
grant execute on function private.submit_pharmacy_verification(uuid) to authenticated;
create function public.submit_pharmacy_verification(p_request_id uuid)
returns void language sql security invoker set search_path = '' as $$
  select private.submit_pharmacy_verification(p_request_id);
$$;
revoke all on function public.submit_pharmacy_verification(uuid) from public, anon;
grant execute on function public.submit_pharmacy_verification(uuid) to authenticated;
