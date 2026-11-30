-- Step 6a admin RPCs. Lock order for mutations: profile, then request.
create function private.get_my_admin_status()
returns table (is_admin boolean, is_aal2 boolean)
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.admin_users a where a.user_id = (select auth.uid())
  ), coalesce((select auth.jwt() ->> 'aal'), '') = 'aal2';
$$;
revoke all on function private.get_my_admin_status() from public, anon, authenticated;
grant execute on function private.get_my_admin_status() to authenticated;
create function public.get_my_admin_status()
returns table (is_admin boolean, is_aal2 boolean)
language sql security invoker set search_path = '' as $$
  select * from private.get_my_admin_status();
$$;
revoke all on function public.get_my_admin_status() from public, anon;
grant execute on function public.get_my_admin_status() to authenticated;

create function private.admin_list_verification_queue(
  p_limit integer default 20, p_after_submitted_at timestamptz default null,
  p_after_id uuid default null
)
returns table (
  request_id uuid, kind text, document_type text, submitted_at timestamptz,
  submitted_full_name text, registration_number text, branch_name_ar text,
  branch_name_en text, claimed_expiry_date date, claimed_by_me boolean,
  claimed_by_other boolean, duplicate_claims_count bigint,
  number_already_verified boolean
)
language plpgsql security definer set search_path = '' as $$
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  if (p_after_submitted_at is null) <> (p_after_id is null) then
    raise exception 'invalid_state';
  end if;
  return query
  select r.id, r.kind, r.document_type, r.submitted_at,
    r.submitted_full_name, r.registration_number, b.name_ar, b.name_en,
    r.claimed_expiry_date,
    coalesce(r.claimed_by = (select auth.uid()) and
      r.claimed_at > now() - interval '20 minutes', false),
    coalesce(r.claimed_by <> (select auth.uid()) and
      r.claimed_at > now() - interval '20 minutes', false),
    (select count(*) from public.verification_requests d
      where d.user_id <> r.user_id and d.status in ('pending', 'approved')
        and d.branch_id = r.branch_id
        and d.registration_number = r.registration_number
        and r.registration_number is not null),
    exists (select 1 from public.verified_credentials c
      where c.user_id <> r.user_id and c.branch_id = r.branch_id
        and c.registration_number = r.registration_number
        and r.registration_number is not null)
  from public.verification_requests r
  left join public.syndicate_branches b on b.id = r.branch_id
  where r.status = 'pending'
    and (p_after_id is null or (r.submitted_at, r.id) >
      (p_after_submitted_at, p_after_id))
  order by r.submitted_at, r.id
  limit least(50, greatest(1, coalesce(p_limit, 20)));
end;
$$;
revoke all on function private.admin_list_verification_queue(integer,timestamptz,uuid)
  from public, anon, authenticated;
grant execute on function private.admin_list_verification_queue(integer,timestamptz,uuid)
  to authenticated;
create function public.admin_list_verification_queue(
  p_limit integer default 20, p_after_submitted_at timestamptz default null,
  p_after_id uuid default null
)
returns table (
  request_id uuid, kind text, document_type text, submitted_at timestamptz,
  submitted_full_name text, registration_number text, branch_name_ar text,
  branch_name_en text, claimed_expiry_date date, claimed_by_me boolean,
  claimed_by_other boolean, duplicate_claims_count bigint,
  number_already_verified boolean
)
language sql security invoker set search_path = '' as $$
  select * from private.admin_list_verification_queue(
    p_limit, p_after_submitted_at, p_after_id);
$$;
revoke all on function public.admin_list_verification_queue(integer,timestamptz,uuid)
  from public, anon;
grant execute on function public.admin_list_verification_queue(integer,timestamptz,uuid)
  to authenticated;

create function private.admin_claim_verification(p_request_id uuid)
returns table (
  request_id uuid, user_id uuid, kind text, document_type text,
  submitted_at timestamptz, submitted_full_name text,
  registration_number text, branch_id smallint, claimed_expiry_date date,
  challenge_code text, upload_batch_id uuid
)
language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid; v_request public.verification_requests%rowtype;
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  select r.user_id into v_user_id from public.verification_requests r
    where r.id = p_request_id;
  if not found then raise exception 'request_not_found'; end if;
  perform 1 from public.profiles p where p.id = v_user_id for update;
  select * into v_request from public.verification_requests r
    where r.id = p_request_id for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status <> 'pending' then raise exception 'invalid_state'; end if;
  if v_request.user_id = (select auth.uid()) then
    raise exception 'cannot_review_own';
  end if;
  if v_request.claimed_by is distinct from (select auth.uid())
    and v_request.claimed_by is not null
    and v_request.claimed_at > now() - interval '20 minutes' then
    raise exception 'already_claimed';
  end if;
  update public.verification_requests r
    set claimed_by = (select auth.uid()), claimed_at = now()
    where r.id = p_request_id;
  insert into public.verification_audit (request_id, actor_id, action)
    values (p_request_id, (select auth.uid()), 'claimed');
  return query select v_request.id, v_request.user_id, v_request.kind,
    v_request.document_type, v_request.submitted_at,
    v_request.submitted_full_name, v_request.registration_number,
    v_request.branch_id, v_request.claimed_expiry_date,
    v_request.challenge_code, v_request.upload_batch_id;
end;
$$;
revoke all on function private.admin_claim_verification(uuid) from public, anon, authenticated;
grant execute on function private.admin_claim_verification(uuid) to authenticated;
create function public.admin_claim_verification(p_request_id uuid)
returns table (
  request_id uuid, user_id uuid, kind text, document_type text,
  submitted_at timestamptz, submitted_full_name text,
  registration_number text, branch_id smallint, claimed_expiry_date date,
  challenge_code text, upload_batch_id uuid
)
language sql security invoker set search_path = '' as $$
  select * from private.admin_claim_verification(p_request_id);
$$;
revoke all on function public.admin_claim_verification(uuid) from public, anon;
grant execute on function public.admin_claim_verification(uuid) to authenticated;

create function private.admin_release_verification(p_request_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid; v_request public.verification_requests%rowtype;
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  select r.user_id into v_user_id from public.verification_requests r
    where r.id = p_request_id;
  if not found then raise exception 'request_not_found'; end if;
  perform 1 from public.profiles p where p.id = v_user_id for update;
  select * into v_request from public.verification_requests r
    where r.id = p_request_id for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status <> 'pending' then raise exception 'invalid_state'; end if;
  if v_request.claimed_by is distinct from (select auth.uid()) then
    raise exception 'not_claimed_by_you';
  end if;
  update public.verification_requests r set claimed_by = null, claimed_at = null
    where r.id = p_request_id;
  insert into public.verification_audit (request_id, actor_id, action)
    values (p_request_id, (select auth.uid()), 'released');
end;
$$;
revoke all on function private.admin_release_verification(uuid) from public, anon, authenticated;
grant execute on function private.admin_release_verification(uuid) to authenticated;
create function public.admin_release_verification(p_request_id uuid)
returns void language sql security invoker set search_path = '' as $$
  select private.admin_release_verification(p_request_id);
$$;
revoke all on function public.admin_release_verification(uuid) from public, anon;
grant execute on function public.admin_release_verification(uuid) to authenticated;

create function private.admin_decide_verification(
  p_request_id uuid, p_decision text, p_reason_code text
)
returns void language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid; v_request public.verification_requests%rowtype;
  v_status text;
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  select r.user_id into v_user_id from public.verification_requests r
    where r.id = p_request_id;
  if not found then raise exception 'request_not_found'; end if;
  -- Match start/submit lock order. Revalidate after both locks.
  perform 1 from public.profiles p where p.id = v_user_id for update;
  select * into v_request from public.verification_requests r
    where r.id = p_request_id for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status <> 'pending' then raise exception 'invalid_state'; end if;
  if v_request.user_id = (select auth.uid()) then
    raise exception 'cannot_review_own';
  end if;
  if v_request.claimed_by is distinct from (select auth.uid())
     or v_request.claimed_at <= now() - interval '20 minutes' then
    raise exception 'not_claimed_by_you';
  end if;
  if p_decision is null or p_decision not in
    ('approve', 'reject', 'needs_resubmission') then
    raise exception 'invalid_decision';
  end if;
  if (p_decision = 'approve' and p_reason_code is not null)
     or (p_decision <> 'approve' and (
       p_reason_code is null or p_reason_code not in (
         'name_mismatch', 'number_mismatch', 'photo_mismatch', 'code_invalid',
         'document_unreadable', 'document_suspicious', 'document_expired', 'other'
       ))) then
    raise exception 'invalid_reason';
  end if;
  if p_decision = 'approve' then
    if v_request.kind = 'pharmacist' and
      (v_request.registration_number is null or v_request.branch_id is null) then
      raise exception 'invalid_state';
    end if;
    if v_request.claimed_expiry_date is null or
      v_request.claimed_expiry_date < (now() at time zone 'Africa/Cairo')::date then
      raise exception 'invalid_expiry';
    end if;
    begin
      insert into public.verified_credentials (
        user_id, kind, registration_number, branch_id, expires_on,
        verified_at, verified_by, request_id
      ) values (
        v_request.user_id, v_request.kind,
        case when v_request.kind = 'pharmacist' then v_request.registration_number end,
        case when v_request.kind = 'pharmacist' then v_request.branch_id end,
        v_request.claimed_expiry_date, now(), (select auth.uid()), p_request_id
      ) on conflict (user_id) do update set
        kind = excluded.kind, registration_number = excluded.registration_number,
        branch_id = excluded.branch_id, expires_on = excluded.expires_on,
        verified_at = excluded.verified_at, verified_by = excluded.verified_by,
        request_id = excluded.request_id;
    exception when unique_violation then
      raise exception 'registration_number_taken';
    end;
  end if;
  v_status := case p_decision when 'approve' then 'approved' else p_decision end;
  update public.verification_requests r set status = v_status,
    reviewed_by = (select auth.uid()), reviewed_at = now(),
    reason_code = p_reason_code, claimed_by = null, claimed_at = null
    where r.id = p_request_id;
  -- Resubmission releases the name lock and invites a new attempt.
  update public.profiles p set verification_status = case p_decision
    when 'approve' then 'verified' when 'reject' then 'rejected'
    else 'unverified' end where p.id = v_request.user_id;
  insert into public.verification_audit (request_id, actor_id, action, reason_code)
    values (p_request_id, (select auth.uid()), v_status, p_reason_code);
end;
$$;
revoke all on function private.admin_decide_verification(uuid,text,text)
  from public, anon, authenticated;
grant execute on function private.admin_decide_verification(uuid,text,text) to authenticated;
create function public.admin_decide_verification(
  p_request_id uuid, p_decision text, p_reason_code text
)
returns void language sql security invoker set search_path = '' as $$
  select private.admin_decide_verification(p_request_id,p_decision,p_reason_code);
$$;
revoke all on function public.admin_decide_verification(uuid,text,text) from public, anon;
grant execute on function public.admin_decide_verification(uuid,text,text) to authenticated;
