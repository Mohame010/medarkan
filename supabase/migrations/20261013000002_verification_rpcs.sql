-- Step 5a: practitioner verification RPCs.

create or replace function private.verification_challenge_code()
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_alphabet constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  v_bytes bytea := extensions.gen_random_bytes(6);
  v_code text := '';
  v_index integer;
begin
  for v_index in 0..5 loop
    v_code := v_code || substr(
      v_alphabet,
      (get_byte(v_bytes, v_index) % length(v_alphabet)) + 1,
      1
    );
  end loop;
  return v_code;
end;
$$;

revoke all on function private.verification_challenge_code() from public, anon, authenticated;

create or replace function private.normalize_verification_registration_number(p_value text)
returns text
language plpgsql
immutable
security definer
set search_path = ''
as $$
declare
  v_value text;
begin
  v_value := upper(btrim(p_value));
  v_value := translate(v_value, '٠١٢٣٤٥٦٧٨٩۰۱۲۳۴۵۶۷۸۹', '01234567890123456789');
  v_value := regexp_replace(v_value, '[[:space:]]+', '', 'g');

  if length(v_value) not between 2 and 50
     or v_value !~ '^[A-Z0-9/-]+$' then
    raise exception 'invalid_registration_number';
  end if;

  return v_value;
end;
$$;

revoke all on function private.normalize_verification_registration_number(text)
  from public, anon, authenticated;

create or replace function private.start_verification(
  p_document_type text,
  p_registration_number text,
  p_branch_id smallint,
  p_claimed_expiry_date date,
  p_claimed_expiry_year integer,
  p_consent boolean,
  p_renew boolean default false
)
returns table (
  request_id uuid,
  challenge_code text,
  challenge_expires_at timestamptz,
  upload_batch_id uuid
)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_profile public.profiles%rowtype;
  v_role text;
  v_kind text;
  v_registration_number text;
  v_expiry_date date;
  v_request public.verification_requests%rowtype;
  v_has_request boolean := false;
  v_code text;
  v_batch uuid;
  v_expires timestamptz;
  v_now timestamptz := now();
  v_cairo_today date := (now() at time zone 'Africa/Cairo')::date;
begin
  if v_uid is null then
    raise exception 'unauthorized';
  end if;

  select * into v_profile
  from public.profiles
  where id = v_uid
  for update;
  if not found then
    raise exception 'profile_missing';
  end if;

  if p_document_type = 'syndicate_card' then
    v_kind := 'pharmacist';
  elsif p_document_type in ('intern_card', 'enrollment_certificate') then
    v_kind := 'intern';
  else
    raise exception 'invalid_document_type';
  end if;

  select ur.role into v_role
  from public.user_roles ur
  where ur.user_id = v_uid
    and ur.role = v_kind
  limit 1;
  if v_role is null then
    raise exception 'wrong_role';
  end if;

  if v_profile.verification_status = 'verified' then
    raise exception 'already_verified';
  end if;

  if p_consent is distinct from true then
    raise exception 'consent_required';
  end if;

  if v_kind = 'pharmacist' then
    if p_registration_number is null then
      raise exception 'invalid_registration_number';
    end if;
    v_registration_number := private.normalize_verification_registration_number(
      p_registration_number
    );
    if p_branch_id is null then
      raise exception 'unknown_reference';
    end if;
    if not exists (
      select 1 from public.syndicate_branches
      where id = p_branch_id and is_active = true
    ) then
      raise exception 'unknown_reference';
    end if;
    if p_claimed_expiry_date is null or p_claimed_expiry_year is not null then
      raise exception 'invalid_expiry';
    end if;
    v_expiry_date := p_claimed_expiry_date;
  else
    if p_registration_number is not null then
      raise exception 'invalid_registration_number';
    end if;
    if p_branch_id is not null then
      raise exception 'unknown_reference';
    end if;
    if p_claimed_expiry_date is not null
       or p_claimed_expiry_year is null then
      raise exception 'invalid_expiry';
    end if;
    if p_claimed_expiry_year < extract(year from v_cairo_today)::integer
       or p_claimed_expiry_year > extract(year from v_cairo_today)::integer + 15 then
      raise exception 'invalid_expiry';
    end if;
    v_expiry_date := make_date(p_claimed_expiry_year, 12, 31);
  end if;

  if v_expiry_date < v_cairo_today
     or v_expiry_date > (v_cairo_today + interval '15 years')::date then
    raise exception 'invalid_expiry';
  end if;

  select * into v_request
  from public.verification_requests
  where user_id = v_uid
    and status in ('draft', 'pending', 'needs_resubmission')
  for update;
  v_has_request := found;

  if v_has_request and v_request.status = 'pending' then
    raise exception 'request_pending';
  end if;

  if v_has_request and v_request.status = 'draft'
     and v_request.challenge_expires_at > v_now
     and p_renew is false then
    return query select v_request.id, v_request.challenge_code,
      v_request.challenge_expires_at, v_request.upload_batch_id;
    return;
  end if;

  if v_profile.verification_attempt_window_started_at is null
     or v_now >= v_profile.verification_attempt_window_started_at + interval '24 hours' then
    v_profile.verification_attempt_window_started_at := v_now;
    v_profile.verification_attempt_count := 0;
  end if;

  if v_profile.verification_attempt_count >= 5 then
    raise exception 'too_many_attempts';
  end if;

  v_code := private.verification_challenge_code();
  v_batch := extensions.gen_random_uuid();
  v_expires := v_now + interval '30 minutes';

  update public.profiles
  set verification_attempt_window_started_at = coalesce(
        v_profile.verification_attempt_window_started_at, v_now
      ),
      verification_attempt_count = v_profile.verification_attempt_count + 1
  where id = v_uid;

  if v_has_request and v_request.status in ('draft', 'needs_resubmission') then
    update public.verification_requests
    set kind = v_kind,
        document_type = p_document_type,
        registration_number = v_registration_number,
        branch_id = p_branch_id,
        claimed_expiry_date = v_expiry_date,
        upload_batch_id = v_batch,
        challenge_code = v_code,
        challenge_expires_at = v_expires,
        consented_at = v_now,
        submitted_at = null,
        submitted_full_name = null,
        files_deleted_at = null,
        status = 'draft'
    where id = v_request.id
    returning id, challenge_code, challenge_expires_at, upload_batch_id
    into request_id, challenge_code, challenge_expires_at, upload_batch_id;
  else
    insert into public.verification_requests (
      user_id, kind, document_type, status, registration_number, branch_id,
      claimed_expiry_date, upload_batch_id, challenge_code,
      challenge_expires_at, consented_at
    ) values (
      v_uid, v_kind, p_document_type, 'draft', v_registration_number, p_branch_id,
      v_expiry_date, v_batch, v_code, v_expires, v_now
    )
    returning id, challenge_code, challenge_expires_at, upload_batch_id
    into request_id, challenge_code, challenge_expires_at, upload_batch_id;
  end if;

  return next;
end;
$$;

revoke all on function private.start_verification(text, text, smallint, date, integer, boolean, boolean)
  from public, anon, authenticated;
grant execute on function private.start_verification(text, text, smallint, date, integer, boolean, boolean)
  to authenticated;

create or replace function public.start_verification(
  p_document_type text,
  p_registration_number text,
  p_branch_id smallint,
  p_claimed_expiry_date date,
  p_claimed_expiry_year integer,
  p_consent boolean,
  p_renew boolean default false
)
returns table (
  request_id uuid,
  challenge_code text,
  challenge_expires_at timestamptz,
  upload_batch_id uuid
)
language sql
security invoker
set search_path = ''
as $$
  select * from private.start_verification(
    p_document_type, p_registration_number, p_branch_id,
    p_claimed_expiry_date, p_claimed_expiry_year, p_consent, p_renew
  );
$$;

revoke all on function public.start_verification(text, text, smallint, date, integer, boolean, boolean)
  from public, anon;
grant execute on function public.start_verification(text, text, smallint, date, integer, boolean, boolean)
  to authenticated;

create or replace function private.submit_verification(p_request_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_request public.verification_requests%rowtype;
  v_profile public.profiles%rowtype;
  v_slot text;
  v_required text[];
begin
  if v_uid is null then
    raise exception 'unauthorized';
  end if;

  select * into v_profile from public.profiles where id = v_uid for update;
  if not found then
    raise exception 'profile_missing';
  end if;

  select * into v_request
  from public.verification_requests
  where id = p_request_id and user_id = v_uid
  for update;
  if not found then
    raise exception 'request_not_found';
  end if;

  if v_request.status <> 'draft' then
    raise exception 'invalid_state';
  end if;
  if v_request.challenge_expires_at <= now() then
    raise exception 'challenge_expired';
  end if;

  v_required := case v_request.document_type
    when 'syndicate_card' then array['card-front.jpg', 'card-back.jpg', 'selfie.jpg']
    when 'intern_card' then array['card-front.jpg', 'card-back.jpg', 'selfie.jpg']
    when 'enrollment_certificate' then array['certificate.jpg', 'selfie.jpg']
    else array[]::text[]
  end;

  foreach v_slot in array v_required loop
    if not exists (
      select 1
      from storage.objects
      where bucket_id = 'pharmacist-verification'
        and name = v_uid::text || '/' || v_request.upload_batch_id::text || '/' || v_slot
        and owner_id = v_uid::text
        and (metadata is null or metadata ->> 'mimetype' is null
             or metadata ->> 'mimetype' = 'image/jpeg')
    ) then
      raise exception 'missing_files';
    end if;
  end loop;

  update public.verification_requests
  set status = 'pending',
      submitted_at = now(),
      submitted_full_name = v_profile.full_name
  where id = v_request.id;

  update public.profiles
  set verification_status = 'pending'
  where id = v_uid;
end;
$$;

revoke all on function private.submit_verification(uuid) from public, anon, authenticated;
grant execute on function private.submit_verification(uuid) to authenticated;

create or replace function public.submit_verification(p_request_id uuid)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.submit_verification(p_request_id);
$$;

revoke all on function public.submit_verification(uuid) from public, anon;
grant execute on function public.submit_verification(uuid) to authenticated;
