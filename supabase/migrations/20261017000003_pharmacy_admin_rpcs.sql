-- Step 7a pharmacy admin RPCs. Mutation lock order: profile, pharmacy, request.

create function private.admin_list_pharmacy_queue(
  p_limit integer default 20, p_after_submitted_at timestamptz default null,
  p_after_id uuid default null
) returns table (
  request_id uuid, applicant_relation text, applicant_id_type text,
  submitted_at timestamptz, pharmacy_name text, license_holder_name text,
  manager_name text, license_number text, governorate_id smallint,
  governorate_name_ar text, governorate_name_en text, address text,
  applicant_full_name text, claimed_by_me boolean, claimed_by_other boolean,
  duplicate_claims_count bigint, license_already_verified boolean
) language plpgsql security definer set search_path = '' as $$
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  if (p_after_submitted_at is null) <> (p_after_id is null) then
    raise exception 'invalid_state';
  end if;
  return query
  select r.id, r.applicant_relation, r.applicant_id_type, r.submitted_at,
    r.submitted_data ->> 'pharmacy_name',
    r.submitted_data ->> 'license_holder_name',
    r.submitted_data ->> 'manager_name',
    r.submitted_data ->> 'license_number',
    (r.submitted_data ->> 'governorate_id')::smallint,
    g.name_ar, g.name_en, r.submitted_data ->> 'address',
    r.submitted_data ->> 'applicant_full_name',
    coalesce(r.claimed_by = (select auth.uid())
      and r.claimed_at > now() - interval '20 minutes', false),
    coalesce(r.claimed_by <> (select auth.uid())
      and r.claimed_at > now() - interval '20 minutes', false),
    (select count(*) from public.pharmacies d
      where d.owner_id <> r.user_id and d.status in ('pending', 'verified')
        and d.governorate_id = (r.submitted_data ->> 'governorate_id')::smallint
        and d.license_number = r.submitted_data ->> 'license_number'),
    exists (select 1 from public.pharmacies d
      where d.owner_id <> r.user_id and d.status = 'verified'
        and d.governorate_id = (r.submitted_data ->> 'governorate_id')::smallint
        and d.license_number = r.submitted_data ->> 'license_number')
  from public.pharmacy_verification_requests r
  left join public.governorates g
    on g.id = (r.submitted_data ->> 'governorate_id')::smallint
  where r.status = 'pending'
    and (p_after_id is null or (r.submitted_at, r.id) >
      (p_after_submitted_at, p_after_id))
  order by r.submitted_at, r.id
  limit least(50, greatest(1, coalesce(p_limit, 20)));
end;
$$;
revoke all on function private.admin_list_pharmacy_queue(integer,timestamptz,uuid)
  from public, anon, authenticated;
grant execute on function private.admin_list_pharmacy_queue(integer,timestamptz,uuid)
  to authenticated;
create function public.admin_list_pharmacy_queue(
  p_limit integer default 20, p_after_submitted_at timestamptz default null,
  p_after_id uuid default null
) returns table (
  request_id uuid, applicant_relation text, applicant_id_type text,
  submitted_at timestamptz, pharmacy_name text, license_holder_name text,
  manager_name text, license_number text, governorate_id smallint,
  governorate_name_ar text, governorate_name_en text, address text,
  applicant_full_name text, claimed_by_me boolean, claimed_by_other boolean,
  duplicate_claims_count bigint, license_already_verified boolean
) language sql security invoker set search_path = '' as $$
  select q.request_id, q.applicant_relation, q.applicant_id_type, q.submitted_at,
    q.pharmacy_name, q.license_holder_name, q.manager_name, q.license_number,
    q.governorate_id, q.governorate_name_ar, q.governorate_name_en, q.address,
    q.applicant_full_name, q.claimed_by_me, q.claimed_by_other,
    q.duplicate_claims_count, q.license_already_verified
  from private.admin_list_pharmacy_queue(
    p_limit, p_after_submitted_at, p_after_id) as q;
$$;
revoke all on function public.admin_list_pharmacy_queue(integer,timestamptz,uuid)
  from public, anon;
grant execute on function public.admin_list_pharmacy_queue(integer,timestamptz,uuid)
  to authenticated;

create function private.admin_claim_pharmacy_verification(p_request_id uuid)
returns table (
  request_id uuid, pharmacy_id uuid, user_id uuid, applicant_relation text,
  applicant_id_type text, applicant_full_name text, submitted_at timestamptz,
  submitted_data jsonb, challenge_code text, upload_batch_id uuid
) language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_user_id uuid; v_pharmacy_id uuid;
  v_request public.pharmacy_verification_requests%rowtype;
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  select r.user_id, r.pharmacy_id into v_user_id, v_pharmacy_id
    from public.pharmacy_verification_requests r where r.id = p_request_id;
  if not found then raise exception 'request_not_found'; end if;
  perform 1 from public.profiles p where p.id = v_user_id for update;
  perform 1 from public.pharmacies p where p.id = v_pharmacy_id for update;
  if not found then raise exception 'request_not_found'; end if;
  select r.* into v_request from public.pharmacy_verification_requests r
    where r.id = p_request_id for update;
  if not found or v_request.user_id <> v_user_id
     or v_request.pharmacy_id <> v_pharmacy_id then
    raise exception 'request_not_found';
  end if;
  if v_request.status <> 'pending' then raise exception 'invalid_state'; end if;
  if v_request.user_id = v_uid then raise exception 'cannot_review_own'; end if;
  if v_request.claimed_by is distinct from v_uid
     and v_request.claimed_by is not null
     and v_request.claimed_at > now() - interval '20 minutes' then
    raise exception 'already_claimed';
  end if;
  update public.pharmacy_verification_requests as r
    set claimed_by = v_uid, claimed_at = now() where r.id = p_request_id;
  insert into public.pharmacy_verification_audit (request_id, actor_id, action)
    values (p_request_id, v_uid, 'claimed');
  return query select v_request.id, v_request.pharmacy_id, v_request.user_id,
    v_request.applicant_relation, v_request.applicant_id_type,
    v_request.applicant_full_name, v_request.submitted_at,
    v_request.submitted_data, v_request.challenge_code,
    v_request.upload_batch_id;
end;
$$;
revoke all on function private.admin_claim_pharmacy_verification(uuid)
  from public, anon, authenticated;
grant execute on function private.admin_claim_pharmacy_verification(uuid)
  to authenticated;
create function public.admin_claim_pharmacy_verification(p_request_id uuid)
returns table (
  request_id uuid, pharmacy_id uuid, user_id uuid, applicant_relation text,
  applicant_id_type text, applicant_full_name text, submitted_at timestamptz,
  submitted_data jsonb, challenge_code text, upload_batch_id uuid
) language sql security invoker set search_path = '' as $$
  select r.request_id, r.pharmacy_id, r.user_id, r.applicant_relation,
    r.applicant_id_type, r.applicant_full_name, r.submitted_at,
    r.submitted_data, r.challenge_code, r.upload_batch_id
  from private.admin_claim_pharmacy_verification(p_request_id) as r;
$$;
revoke all on function public.admin_claim_pharmacy_verification(uuid)
  from public, anon;
grant execute on function public.admin_claim_pharmacy_verification(uuid)
  to authenticated;

create function private.admin_release_pharmacy_verification(p_request_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_user_id uuid; v_pharmacy_id uuid;
  v_request public.pharmacy_verification_requests%rowtype;
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  select r.user_id, r.pharmacy_id into v_user_id, v_pharmacy_id
    from public.pharmacy_verification_requests r where r.id = p_request_id;
  if not found then raise exception 'request_not_found'; end if;
  perform 1 from public.profiles p where p.id = v_user_id for update;
  perform 1 from public.pharmacies p where p.id = v_pharmacy_id for update;
  if not found then raise exception 'request_not_found'; end if;
  select r.* into v_request from public.pharmacy_verification_requests r
    where r.id = p_request_id for update;
  if not found or v_request.user_id <> v_user_id
     or v_request.pharmacy_id <> v_pharmacy_id then
    raise exception 'request_not_found';
  end if;
  if v_request.status <> 'pending' then raise exception 'invalid_state'; end if;
  if v_request.claimed_by is distinct from v_uid then
    raise exception 'not_claimed_by_you';
  end if;
  update public.pharmacy_verification_requests as r
    set claimed_by = null, claimed_at = null where r.id = p_request_id;
  insert into public.pharmacy_verification_audit (request_id, actor_id, action)
    values (p_request_id, v_uid, 'released');
end;
$$;
revoke all on function private.admin_release_pharmacy_verification(uuid)
  from public, anon, authenticated;
grant execute on function private.admin_release_pharmacy_verification(uuid)
  to authenticated;
create function public.admin_release_pharmacy_verification(p_request_id uuid)
returns void language sql security invoker set search_path = '' as $$
  select private.admin_release_pharmacy_verification(p_request_id);
$$;
revoke all on function public.admin_release_pharmacy_verification(uuid)
  from public, anon;
grant execute on function public.admin_release_pharmacy_verification(uuid)
  to authenticated;

create function private.admin_decide_pharmacy_verification(
  p_request_id uuid, p_decision text, p_reason_code text
) returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_user_id uuid; v_pharmacy_id uuid; v_status text;
  v_request public.pharmacy_verification_requests%rowtype;
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  select r.user_id, r.pharmacy_id into v_user_id, v_pharmacy_id
    from public.pharmacy_verification_requests r where r.id = p_request_id;
  if not found then raise exception 'request_not_found'; end if;
  perform 1 from public.profiles p where p.id = v_user_id for update;
  perform 1 from public.pharmacies p where p.id = v_pharmacy_id for update;
  if not found then raise exception 'request_not_found'; end if;
  select r.* into v_request from public.pharmacy_verification_requests r
    where r.id = p_request_id for update;
  if not found or v_request.user_id <> v_user_id
     or v_request.pharmacy_id <> v_pharmacy_id then
    raise exception 'request_not_found';
  end if;
  if v_request.status <> 'pending' then raise exception 'invalid_state'; end if;
  if v_request.user_id = v_uid then raise exception 'cannot_review_own'; end if;
  if v_request.claimed_by is distinct from v_uid
     or v_request.claimed_at <= now() - interval '20 minutes' then
    raise exception 'not_claimed_by_you';
  end if;
  if p_decision is null or p_decision not in
    ('approve', 'reject', 'needs_resubmission') then
    raise exception 'invalid_decision';
  end if;
  if (p_decision = 'approve' and p_reason_code is not null) or
     (p_decision <> 'approve' and (p_reason_code is null or p_reason_code not in (
       'applicant_mismatch', 'license_mismatch', 'facade_mismatch', 'code_invalid',
       'document_unreadable', 'document_suspicious', 'authorization_missing', 'other'
     ))) then raise exception 'invalid_reason'; end if;
  v_status := case when p_decision = 'approve' then 'approved' else p_decision end;
  if p_decision = 'approve' then
    begin
      update public.pharmacies as p set status = 'verified'
        where p.id = v_pharmacy_id;
    exception when unique_violation then
      raise exception 'license_taken';
    end;
    update public.profiles as p set verification_status = 'verified'
      where p.id = v_user_id;
  elsif p_decision = 'reject' then
    update public.pharmacies as p set status = 'rejected'
      where p.id = v_pharmacy_id;
  else
    update public.pharmacies as p set status = 'unverified'
      where p.id = v_pharmacy_id;
  end if;
  update public.pharmacy_verification_requests as r set status = v_status,
    reviewed_by = v_uid, reviewed_at = now(), reason_code = p_reason_code,
    claimed_by = null, claimed_at = null where r.id = p_request_id;
  if p_decision <> 'approve' then
    update public.profiles as p set verification_status =
      case when p_decision = 'reject' then 'rejected' else 'unverified' end
    where p.id = v_user_id and p.verification_status <> 'verified'
      and not exists (select 1 from public.pharmacy_verification_requests r
        where r.user_id = v_user_id and r.id <> p_request_id and r.status = 'pending')
      and not exists (select 1 from public.verification_requests r
        where r.user_id = v_user_id and r.status = 'pending');
  end if;
  insert into public.pharmacy_verification_audit (
    request_id, actor_id, action, reason_code
  ) values (p_request_id, v_uid, v_status, p_reason_code);
end;
$$;
revoke all on function private.admin_decide_pharmacy_verification(uuid,text,text)
  from public, anon, authenticated;
grant execute on function private.admin_decide_pharmacy_verification(uuid,text,text)
  to authenticated;
create function public.admin_decide_pharmacy_verification(
  p_request_id uuid, p_decision text, p_reason_code text
) returns void language sql security invoker set search_path = '' as $$
  select private.admin_decide_pharmacy_verification(
    p_request_id, p_decision, p_reason_code);
$$;
revoke all on function public.admin_decide_pharmacy_verification(uuid,text,text)
  from public, anon;
grant execute on function public.admin_decide_pharmacy_verification(uuid,text,text)
  to authenticated;
