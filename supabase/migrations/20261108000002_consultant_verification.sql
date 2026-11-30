-- Step 14b: legal consultant verification, review, Storage, purge, and notices.

create table public.consultant_verification_requests (
  id uuid primary key default extensions.gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'draft' check (status in (
    'draft','pending','needs_resubmission','approved','rejected'
  )),
  request_purpose text not null check (request_purpose in ('new','renewal')),
  bar_registration_number text not null,
  bar_branch_id smallint not null references public.bar_branches(id),
  bar_grade text not null check (bar_grade in (
    'under_training','primary_courts','appeal_courts','cassation_courts'
  )),
  bar_first_registration_year smallint not null check (
    bar_first_registration_year >= 1960
  ),
  proof_year smallint not null,
  upload_batch_id uuid not null,
  challenge_code text not null check (char_length(challenge_code) = 6),
  challenge_expires_at timestamptz not null,
  consented_at timestamptz not null,
  submitted_at timestamptz,
  submitted_full_name text,
  claimed_by uuid references auth.users(id) on delete set null,
  claimed_at timestamptz,
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  reason_code text check (reason_code is null or reason_code in (
    'name_mismatch','number_mismatch','photo_mismatch','code_invalid',
    'document_unreadable','document_suspicious','proof_not_current','other'
  )),
  files_deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint consultant_verification_requests_claim_pair_check check (
    (claimed_by is null) = (claimed_at is null)
  )
);
create unique index uq_consultant_verification_requests_one_open
  on public.consultant_verification_requests (user_id)
  where status in ('draft','pending','needs_resubmission');
create index idx_consultant_verification_requests_user_status
  on public.consultant_verification_requests (user_id,status);
create index idx_consultant_verification_requests_user_batch
  on public.consultant_verification_requests (user_id,upload_batch_id,status);
create index idx_consultant_verification_requests_pending_queue
  on public.consultant_verification_requests (submitted_at,id)
  where status = 'pending';
create index idx_consultant_verification_requests_claimed_by
  on public.consultant_verification_requests (claimed_by)
  where claimed_by is not null;
create index idx_consultant_verification_requests_duplicate_claim
  on public.consultant_verification_requests (
    bar_branch_id,bar_registration_number,user_id
  ) where status in ('pending','approved');
create trigger set_consultant_verification_requests_updated_at
  before update on public.consultant_verification_requests
  for each row execute function private.set_updated_at();
create trigger clear_consultant_verification_claim_timestamp
  before update of claimed_by on public.consultant_verification_requests
  for each row execute function private.clear_verification_claim_timestamp();
alter table public.consultant_verification_requests enable row level security;
revoke all on public.consultant_verification_requests
  from public,anon,authenticated;
grant select (
  id,user_id,status,request_purpose,bar_registration_number,bar_branch_id,
  bar_grade,bar_first_registration_year,proof_year,upload_batch_id,
  challenge_code,challenge_expires_at,submitted_at,submitted_full_name,
  reason_code,created_at,updated_at
) on public.consultant_verification_requests to authenticated;
create policy consultant_verification_requests_select_own
  on public.consultant_verification_requests for select to authenticated
  using ((select auth.uid()) = user_id);

create table public.consultant_credentials (
  user_id uuid primary key references auth.users(id) on delete cascade,
  bar_registration_number text not null,
  bar_branch_id smallint not null references public.bar_branches(id),
  proof_year smallint not null,
  expires_on date not null,
  verified_at timestamptz not null,
  first_verified_at timestamptz not null,
  verified_by uuid not null,
  request_id uuid not null references public.consultant_verification_requests(id)
    on delete cascade,
  constraint uq_consultant_credentials_bar_number
    unique (bar_branch_id,bar_registration_number),
  constraint consultant_credentials_expiry_check check (
    expires_on = make_date(proof_year,12,31)
  )
);
create index idx_consultant_credentials_bar_branch_id
  on public.consultant_credentials (bar_branch_id);
create index idx_consultant_credentials_expires_on
  on public.consultant_credentials (expires_on,user_id);
alter table public.consultant_credentials enable row level security;
revoke all on public.consultant_credentials from public,anon,authenticated;
grant select (
  user_id,bar_registration_number,bar_branch_id,proof_year,expires_on,
  verified_at,first_verified_at,request_id
) on public.consultant_credentials to authenticated;
create policy consultant_credentials_select_own
  on public.consultant_credentials for select to authenticated
  using ((select auth.uid()) = user_id);

create table public.consultant_verification_audit (
  id bigint generated always as identity primary key,
  request_id uuid not null,
  actor_id uuid not null,
  action text not null check (action in (
    'claimed','released','approved','rejected','needs_resubmission','files_purged'
  )),
  reason_code text check (reason_code is null or reason_code in (
    'name_mismatch','number_mismatch','photo_mismatch','code_invalid',
    'document_unreadable','document_suspicious','proof_not_current','other'
  )),
  created_at timestamptz not null default now()
);
create index idx_consultant_verification_audit_request_created
  on public.consultant_verification_audit (request_id,created_at);
create index idx_consultant_verification_audit_actor_created
  on public.consultant_verification_audit (actor_id,created_at);
alter table public.consultant_verification_audit enable row level security;
revoke all on public.consultant_verification_audit
  from public,anon,authenticated,service_role;
revoke all on sequence public.consultant_verification_audit_id_seq
  from public,anon,authenticated,service_role;

create function private.prevent_consultant_verification_audit_change()
returns trigger language plpgsql set search_path = '' as $$
begin
  if current_user <> (
    select pg_catalog.pg_get_userbyid(c.relowner)
    from pg_catalog.pg_class as c
    where c.oid = 'public.consultant_verification_audit'::pg_catalog.regclass
  ) then
    raise exception 'audit_immutable';
  end if;
  return case when tg_op = 'DELETE' then old else new end;
end;
$$;
revoke all on function private.prevent_consultant_verification_audit_change()
  from public,anon,authenticated,service_role;
create trigger consultant_verification_audit_immutable
  before update or delete on public.consultant_verification_audit
  for each row execute function private.prevent_consultant_verification_audit_change();

create function private.check_consultant_bar_fields_lock()
returns trigger language plpgsql set search_path = '' as $$
begin
  if current_user in ('authenticated','anon')
     and (new.bar_registration_number,new.bar_branch_id,new.bar_grade,
       new.bar_first_registration_year) is distinct from
       (old.bar_registration_number,old.bar_branch_id,old.bar_grade,
       old.bar_first_registration_year)
     and (
       exists (select 1 from public.consultant_credentials as c
         where c.user_id = old.user_id)
       or exists (select 1 from public.consultant_verification_requests as r
         where r.user_id = old.user_id and r.status = 'pending')
     ) then
    raise exception 'invalid_state';
  end if;
  return new;
end;
$$;
revoke all on function private.check_consultant_bar_fields_lock()
  from public,anon,authenticated,service_role;
create trigger check_consultant_bar_fields_lock
  before update of bar_registration_number,bar_branch_id,bar_grade,
    bar_first_registration_year on public.consultant_profiles
  for each row execute function private.check_consultant_bar_fields_lock();

-- Shared by all three start pipelines after the redefinitions below. The
-- caller must already hold the profile row lock.
create function private.issue_verification_challenge(
  p_user_id uuid,p_now timestamptz
) returns table (
  challenge_code text,upload_batch_id uuid,challenge_expires_at timestamptz
) language plpgsql security definer set search_path = '' as $$
declare
  v_started_at timestamptz;
  v_count integer;
begin
  select p.verification_attempt_window_started_at,p.verification_attempt_count
    into v_started_at,v_count
  from public.profiles as p where p.id = p_user_id;
  if not found then raise exception 'profile_missing'; end if;
  if v_started_at is null or p_now >= v_started_at + interval '24 hours' then
    v_started_at := p_now;
    v_count := 0;
  end if;
  if v_count >= 5 then raise exception 'too_many_attempts'; end if;
  update public.profiles as p
  set verification_attempt_window_started_at = v_started_at,
      verification_attempt_count = v_count + 1
  where p.id = p_user_id;
  return query select private.verification_challenge_code(),
    extensions.gen_random_uuid(),p_now + interval '30 minutes';
end;
$$;
revoke all on function private.issue_verification_challenge(uuid,timestamptz)
  from public,anon,authenticated,service_role;

create function private.verification_slot_allowed(
  p_request_type text,p_subtype text,p_slot text
) returns boolean language sql immutable set search_path = '' as $$
  select case p_request_type
    when 'practitioner' then
      (p_subtype in ('syndicate_card','intern_card') and
        p_slot in ('card-front.jpg','card-back.jpg','selfie.jpg'))
      or (p_subtype = 'enrollment_certificate' and
        p_slot in ('certificate.jpg','selfie.jpg'))
    when 'pharmacy' then
      p_slot in ('id-front.jpg','id-back.jpg','license.jpg','facade.jpg')
      or (p_subtype = 'lessee_partner' and p_slot = 'authorization.jpg')
    when 'consultant' then
      p_slot in ('bar-front.jpg','bar-back.jpg','selfie.jpg','proof.jpg')
    else false
  end;
$$;
revoke all on function private.verification_slot_allowed(text,text,text)
  from public,anon,authenticated,service_role;

create function private.verification_lease_active(
  p_claimed_by uuid,p_claimed_at timestamptz,p_actor_id uuid
) returns boolean language sql stable set search_path = '' as $$
  select coalesce(
    p_claimed_by = p_actor_id
      and p_claimed_at > now() - interval '20 minutes',
    false
  );
$$;
revoke all on function private.verification_lease_active(uuid,timestamptz,uuid)
  from public,anon,authenticated,service_role;

create function private.has_current_consultant_credential(p_user_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.consultant_credentials as c
    join public.consultant_profiles as p on p.user_id = c.user_id
    where c.user_id = p_user_id
      and c.expires_on >= (now() at time zone 'Africa/Cairo')::date
      and p.is_listed = true and p.is_suspended = false
  );
$$;
revoke all on function private.has_current_consultant_credential(uuid)
  from public,anon,authenticated,service_role;

create function private.start_consultant_verification(
  p_proof_year smallint,p_consent boolean,p_renew boolean default false
) returns table (
  request_id uuid,challenge_code text,challenge_expires_at timestamptz,
  upload_batch_id uuid
) language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_profile public.profiles%rowtype;
  v_consultant public.consultant_profiles%rowtype;
  v_credential public.consultant_credentials%rowtype;
  v_request public.consultant_verification_requests%rowtype;
  v_now timestamptz := now();
  v_today date := (now() at time zone 'Africa/Cairo')::date;
  v_year smallint := extract(year from (now() at time zone 'Africa/Cairo'))::smallint;
  v_purpose text;
  v_issue record;
  v_has_request boolean := false;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select p.* into v_profile from public.profiles as p
    where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists (select 1 from public.user_roles as r
    where r.user_id = v_uid and r.role = 'legal_consultant') then
    raise exception 'wrong_role';
  end if;
  if p_consent is distinct from true then raise exception 'consent_required'; end if;
  if p_proof_year is null or p_proof_year not in (v_year,v_year - 1) then
    raise exception 'invalid_proof_year';
  end if;
  select c.* into v_consultant from public.consultant_profiles as c
    where c.user_id = v_uid;
  if not found then raise exception 'profile_missing'; end if;
  select c.* into v_credential from public.consultant_credentials as c
    where c.user_id = v_uid;
  if p_renew then
    if not found or v_credential.expires_on > v_today + 30 then
      raise exception 'renewal_not_available';
    end if;
    v_purpose := 'renewal';
  else
    if found then raise exception 'already_verified'; end if;
    v_purpose := 'new';
  end if;
  select r.* into v_request from public.consultant_verification_requests as r
    where r.user_id = v_uid
      and r.status in ('draft','pending','needs_resubmission')
    for update;
  v_has_request := found;
  if v_has_request and v_request.status = 'pending' then
    raise exception 'request_pending';
  end if;
  if v_has_request and v_request.status = 'draft'
     and v_request.challenge_expires_at > v_now
     and v_request.request_purpose = v_purpose
     and v_request.proof_year = p_proof_year then
    return query select v_request.id,v_request.challenge_code,
      v_request.challenge_expires_at,v_request.upload_batch_id;
    return;
  end if;
  select * into v_issue
  from private.issue_verification_challenge(v_uid,v_now);
  if v_has_request then
    update public.consultant_verification_requests as r set
      status = 'draft',request_purpose = v_purpose,
      bar_registration_number = v_consultant.bar_registration_number,
      bar_branch_id = v_consultant.bar_branch_id,
      bar_grade = v_consultant.bar_grade,
      bar_first_registration_year = v_consultant.bar_first_registration_year,
      proof_year = p_proof_year,upload_batch_id = v_issue.upload_batch_id,
      challenge_code = v_issue.challenge_code,
      challenge_expires_at = v_issue.challenge_expires_at,
      consented_at = v_now,submitted_at = null,submitted_full_name = null,
      claimed_by = null,claimed_at = null,reviewed_by = null,reviewed_at = null,
      reason_code = null,files_deleted_at = null
    where r.id = v_request.id
    returning r.id,r.challenge_code,r.challenge_expires_at,r.upload_batch_id
      into request_id,challenge_code,challenge_expires_at,upload_batch_id;
  else
    insert into public.consultant_verification_requests as r (
      user_id,request_purpose,bar_registration_number,bar_branch_id,bar_grade,
      bar_first_registration_year,proof_year,upload_batch_id,challenge_code,
      challenge_expires_at,consented_at
    ) values (
      v_uid,v_purpose,v_consultant.bar_registration_number,
      v_consultant.bar_branch_id,v_consultant.bar_grade,
      v_consultant.bar_first_registration_year,p_proof_year,
      v_issue.upload_batch_id,v_issue.challenge_code,
      v_issue.challenge_expires_at,v_now
    ) returning r.id,r.challenge_code,r.challenge_expires_at,r.upload_batch_id
      into request_id,challenge_code,challenge_expires_at,upload_batch_id;
  end if;
  return next;
end;
$$;
revoke all on function private.start_consultant_verification(smallint,boolean,boolean)
  from public,anon,authenticated;
grant execute on function private.start_consultant_verification(smallint,boolean,boolean)
  to authenticated;
create function public.start_consultant_verification(
  p_proof_year smallint,p_consent boolean,p_renew boolean default false
) returns table (
  request_id uuid,challenge_code text,challenge_expires_at timestamptz,
  upload_batch_id uuid
) language sql security invoker set search_path = '' as $$
  select * from private.start_consultant_verification(
    p_proof_year,p_consent,p_renew
  );
$$;
revoke all on function public.start_consultant_verification(smallint,boolean,boolean)
  from public,anon;
grant execute on function public.start_consultant_verification(smallint,boolean,boolean)
  to authenticated;

create function private.submit_consultant_verification(p_request_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_profile public.profiles%rowtype;
  v_request public.consultant_verification_requests%rowtype;
  v_slot text;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select p.* into v_profile from public.profiles as p
    where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  select r.* into v_request from public.consultant_verification_requests as r
    where r.id = p_request_id and r.user_id = v_uid for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status <> 'draft' then raise exception 'invalid_state'; end if;
  if v_request.challenge_expires_at <= now() then
    raise exception 'challenge_expired';
  end if;
  foreach v_slot in array array[
    'bar-front.jpg','bar-back.jpg','selfie.jpg','proof.jpg'
  ] loop
    if not exists (
      select 1 from storage.objects as o
      where o.bucket_id = 'pharmacist-verification'
        and o.name = v_uid::text || '/' ||
          v_request.upload_batch_id::text || '/' || v_slot
        and o.owner_id = v_uid::text
        and (o.metadata is null or o.metadata ->> 'mimetype' is null
          or o.metadata ->> 'mimetype' = 'image/jpeg')
    ) then raise exception 'missing_files'; end if;
  end loop;
  update public.consultant_verification_requests as r
  set status = 'pending',submitted_at = now(),
      submitted_full_name = v_profile.full_name
  where r.id = p_request_id;
  update public.profiles as p set verification_status = 'pending'
    where p.id = v_uid and p.verification_status in ('unverified','rejected');
end;
$$;
revoke all on function private.submit_consultant_verification(uuid)
  from public,anon,authenticated;
grant execute on function private.submit_consultant_verification(uuid)
  to authenticated;
create function public.submit_consultant_verification(p_request_id uuid)
returns void language sql security invoker set search_path = '' as $$
  select private.submit_consultant_verification(p_request_id);
$$;
revoke all on function public.submit_consultant_verification(uuid)
  from public,anon;
grant execute on function public.submit_consultant_verification(uuid)
  to authenticated;

create function private.admin_list_consultant_queue(
  p_limit integer default 20,p_after_submitted_at timestamptz default null,
  p_after_id uuid default null
) returns table (
  request_id uuid,request_purpose text,submitted_at timestamptz,
  submitted_full_name text,bar_registration_number text,
  bar_branch_id smallint,bar_branch_name_ar text,bar_branch_name_en text,
  bar_grade text,bar_first_registration_year smallint,proof_year smallint,
  claimed_by_me boolean,claimed_by_other boolean,
  duplicate_claims_count bigint,number_already_verified boolean
) language plpgsql security definer set search_path = '' as $$
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  if (p_after_submitted_at is null) <> (p_after_id is null) then
    raise exception 'invalid_state';
  end if;
  return query select r.id,r.request_purpose,r.submitted_at,
    r.submitted_full_name,r.bar_registration_number,r.bar_branch_id,
    b.name_ar,b.name_en,r.bar_grade,r.bar_first_registration_year,r.proof_year,
    private.verification_lease_active(
      r.claimed_by,r.claimed_at,(select auth.uid())
    ),
    coalesce(r.claimed_by <> (select auth.uid()) and
      r.claimed_at > now() - interval '20 minutes',false),
    (select count(*) from public.consultant_verification_requests as d
      where d.user_id <> r.user_id and d.status in ('pending','approved')
        and d.bar_branch_id = r.bar_branch_id
        and d.bar_registration_number = r.bar_registration_number),
    exists (select 1 from public.consultant_credentials as c
      where c.user_id <> r.user_id
        and c.bar_branch_id = r.bar_branch_id
        and c.bar_registration_number = r.bar_registration_number)
  from public.consultant_verification_requests as r
  join public.bar_branches as b on b.id = r.bar_branch_id
  where r.status = 'pending'
    and (p_after_id is null or (r.submitted_at,r.id) >
      (p_after_submitted_at,p_after_id))
  order by r.submitted_at,r.id
  limit least(50,greatest(1,coalesce(p_limit,20)));
end;
$$;
revoke all on function private.admin_list_consultant_queue(integer,timestamptz,uuid)
  from public,anon,authenticated;
grant execute on function private.admin_list_consultant_queue(integer,timestamptz,uuid)
  to authenticated;
create function public.admin_list_consultant_queue(
  p_limit integer default 20,p_after_submitted_at timestamptz default null,
  p_after_id uuid default null
) returns table (
  request_id uuid,request_purpose text,submitted_at timestamptz,
  submitted_full_name text,bar_registration_number text,
  bar_branch_id smallint,bar_branch_name_ar text,bar_branch_name_en text,
  bar_grade text,bar_first_registration_year smallint,proof_year smallint,
  claimed_by_me boolean,claimed_by_other boolean,
  duplicate_claims_count bigint,number_already_verified boolean
) language sql security invoker set search_path = '' as $$
  select * from private.admin_list_consultant_queue(
    p_limit,p_after_submitted_at,p_after_id
  );
$$;
revoke all on function public.admin_list_consultant_queue(integer,timestamptz,uuid)
  from public,anon;
grant execute on function public.admin_list_consultant_queue(integer,timestamptz,uuid)
  to authenticated;

create function private.admin_claim_consultant_verification(p_request_id uuid)
returns table (
  request_id uuid,user_id uuid,request_purpose text,submitted_at timestamptz,
  submitted_full_name text,bar_registration_number text,
  bar_branch_id smallint,bar_grade text,bar_first_registration_year smallint,
  proof_year smallint,challenge_code text,upload_batch_id uuid
) language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_user_id uuid;
  v_request public.consultant_verification_requests%rowtype;
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  select r.user_id into v_user_id
  from public.consultant_verification_requests as r where r.id = p_request_id;
  if not found then raise exception 'request_not_found'; end if;
  perform 1 from public.profiles as p where p.id = v_user_id for update;
  select r.* into v_request
  from public.consultant_verification_requests as r
  where r.id = p_request_id for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status <> 'pending' then raise exception 'invalid_state'; end if;
  if v_request.user_id = v_uid then raise exception 'cannot_review_own'; end if;
  if v_request.claimed_by is distinct from v_uid
     and v_request.claimed_by is not null
     and v_request.claimed_at > now() - interval '20 minutes' then
    raise exception 'already_claimed';
  end if;
  update public.consultant_verification_requests as r
  set claimed_by = v_uid,claimed_at = now() where r.id = p_request_id;
  insert into public.consultant_verification_audit(
    request_id,actor_id,action
  ) values (p_request_id,v_uid,'claimed');
  return query select v_request.id,v_request.user_id,v_request.request_purpose,
    v_request.submitted_at,v_request.submitted_full_name,
    v_request.bar_registration_number,v_request.bar_branch_id,
    v_request.bar_grade,v_request.bar_first_registration_year,
    v_request.proof_year,v_request.challenge_code,v_request.upload_batch_id;
end;
$$;
revoke all on function private.admin_claim_consultant_verification(uuid)
  from public,anon,authenticated;
grant execute on function private.admin_claim_consultant_verification(uuid)
  to authenticated;
create function public.admin_claim_consultant_verification(p_request_id uuid)
returns table (
  request_id uuid,user_id uuid,request_purpose text,submitted_at timestamptz,
  submitted_full_name text,bar_registration_number text,
  bar_branch_id smallint,bar_grade text,bar_first_registration_year smallint,
  proof_year smallint,challenge_code text,upload_batch_id uuid
) language sql security invoker set search_path = '' as $$
  select * from private.admin_claim_consultant_verification(p_request_id);
$$;
revoke all on function public.admin_claim_consultant_verification(uuid)
  from public,anon;
grant execute on function public.admin_claim_consultant_verification(uuid)
  to authenticated;

create function private.admin_release_consultant_verification(p_request_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_user_id uuid;
  v_request public.consultant_verification_requests%rowtype;
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  select r.user_id into v_user_id
  from public.consultant_verification_requests as r where r.id = p_request_id;
  if not found then raise exception 'request_not_found'; end if;
  perform 1 from public.profiles as p where p.id = v_user_id for update;
  select r.* into v_request
  from public.consultant_verification_requests as r
  where r.id = p_request_id for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status <> 'pending' then raise exception 'invalid_state'; end if;
  if v_request.claimed_by is distinct from v_uid then
    raise exception 'not_claimed_by_you';
  end if;
  update public.consultant_verification_requests as r
  set claimed_by = null,claimed_at = null where r.id = p_request_id;
  insert into public.consultant_verification_audit(
    request_id,actor_id,action
  ) values (p_request_id,v_uid,'released');
end;
$$;
revoke all on function private.admin_release_consultant_verification(uuid)
  from public,anon,authenticated;
grant execute on function private.admin_release_consultant_verification(uuid)
  to authenticated;
create function public.admin_release_consultant_verification(p_request_id uuid)
returns void language sql security invoker set search_path = '' as $$
  select private.admin_release_consultant_verification(p_request_id);
$$;
revoke all on function public.admin_release_consultant_verification(uuid)
  from public,anon;
grant execute on function public.admin_release_consultant_verification(uuid)
  to authenticated;

create function private.admin_decide_consultant_verification(
  p_request_id uuid,p_decision text,p_reason_code text
) returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_user_id uuid;
  v_status text;
  v_expiry date;
  v_first_verified_at timestamptz;
  v_request public.consultant_verification_requests%rowtype;
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  select r.user_id into v_user_id
  from public.consultant_verification_requests as r where r.id = p_request_id;
  if not found then raise exception 'request_not_found'; end if;
  perform 1 from public.profiles as p where p.id = v_user_id for update;
  select r.* into v_request
  from public.consultant_verification_requests as r
  where r.id = p_request_id for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status <> 'pending' then raise exception 'invalid_state'; end if;
  if v_request.user_id = v_uid then raise exception 'cannot_review_own'; end if;
  if not private.verification_lease_active(
    v_request.claimed_by,v_request.claimed_at,v_uid
  ) then raise exception 'not_claimed_by_you'; end if;
  if p_decision is null or p_decision not in
    ('approve','reject','needs_resubmission') then
    raise exception 'invalid_decision';
  end if;
  if (p_decision = 'approve' and p_reason_code is not null)
     or (p_decision <> 'approve' and (
       p_reason_code is null or p_reason_code not in (
         'name_mismatch','number_mismatch','photo_mismatch','code_invalid',
         'document_unreadable','document_suspicious','proof_not_current','other'
       )
     )) then raise exception 'invalid_reason'; end if;
  v_status := case when p_decision = 'approve' then 'approved'
    else p_decision end;
  if p_decision = 'approve' then
    v_expiry := make_date(v_request.proof_year,12,31);
    if v_expiry < (now() at time zone 'Africa/Cairo')::date then
      raise exception 'invalid_expiry';
    end if;
    select c.first_verified_at into v_first_verified_at
    from public.consultant_credentials as c where c.user_id = v_user_id;
    select coalesce(v_first_verified_at,c.first_verified_at,now())
      into v_first_verified_at
    from public.consultant_profiles as c where c.user_id = v_user_id;
    if not found then raise exception 'profile_missing'; end if;
    begin
      insert into public.consultant_credentials as c (
        user_id,bar_registration_number,bar_branch_id,proof_year,expires_on,
        verified_at,first_verified_at,verified_by,request_id
      ) values (
        v_user_id,v_request.bar_registration_number,v_request.bar_branch_id,
        v_request.proof_year,v_expiry,now(),v_first_verified_at,v_uid,p_request_id
      ) on conflict (user_id) do update set
        bar_registration_number = excluded.bar_registration_number,
        bar_branch_id = excluded.bar_branch_id,
        proof_year = excluded.proof_year,expires_on = excluded.expires_on,
        verified_at = excluded.verified_at,
        first_verified_at = c.first_verified_at,
        verified_by = excluded.verified_by,request_id = excluded.request_id;
    exception when unique_violation then
      raise exception 'registration_number_taken';
    end;
    update public.consultant_profiles as c
    set first_verified_at = coalesce(c.first_verified_at,v_first_verified_at),
        is_listed = true
    where c.user_id = v_user_id;
    update public.profiles as p set verification_status = 'verified'
    where p.id = v_user_id;
  end if;
  update public.consultant_verification_requests as r
  set status = v_status,reviewed_by = v_uid,reviewed_at = now(),
      reason_code = p_reason_code,claimed_by = null,claimed_at = null
  where r.id = p_request_id;
  if p_decision <> 'approve'
     and not exists (select 1 from public.consultant_credentials as c
       where c.user_id = v_user_id) then
    update public.consultant_profiles as c set is_listed = false
      where c.user_id = v_user_id;
    update public.profiles as p set verification_status =
      case when p_decision = 'reject' then 'rejected' else 'unverified' end
    where p.id = v_user_id and p.verification_status <> 'verified'
      and not exists (select 1 from public.verification_requests as r
        where r.user_id = v_user_id and r.status = 'pending')
      and not exists (select 1 from public.pharmacy_verification_requests as r
        where r.user_id = v_user_id and r.status = 'pending')
      and not exists (select 1 from public.consultant_verification_requests as r
        where r.user_id = v_user_id and r.id <> p_request_id
          and r.status = 'pending');
  end if;
  insert into public.consultant_verification_audit(
    request_id,actor_id,action,reason_code
  ) values (p_request_id,v_uid,v_status,p_reason_code);
end;
$$;
revoke all on function private.admin_decide_consultant_verification(uuid,text,text)
  from public,anon,authenticated;
grant execute on function private.admin_decide_consultant_verification(uuid,text,text)
  to authenticated;
create function public.admin_decide_consultant_verification(
  p_request_id uuid,p_decision text,p_reason_code text
) returns void language sql security invoker set search_path = '' as $$
  select private.admin_decide_consultant_verification(
    p_request_id,p_decision,p_reason_code
  );
$$;
revoke all on function public.admin_decide_consultant_verification(uuid,text,text)
  from public,anon;
grant execute on function public.admin_decide_consultant_verification(uuid,text,text)
  to authenticated;

create or replace function private.can_upload_verification_file(
  p_bucket_id text,p_object_name text
) returns boolean language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_batch uuid;
  v_slot text;
begin
  if v_uid is null or p_bucket_id <> 'pharmacist-verification'
     or p_object_name !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(card-front|card-back|selfie|certificate|id-front|id-back|license|facade|authorization|bar-front|bar-back|proof)[.]jpg$'
     or split_part(p_object_name,'/',1) <> v_uid::text then
    return false;
  end if;
  v_batch := split_part(p_object_name,'/',2)::uuid;
  v_slot := split_part(p_object_name,'/',3);
  return exists (
    select 1 from public.verification_requests as r
    where r.user_id = v_uid and r.status = 'draft'
      and r.upload_batch_id = v_batch and r.challenge_expires_at > now()
      and private.verification_slot_allowed(
        'practitioner',r.document_type,v_slot
      )
  ) or exists (
    select 1 from public.pharmacy_verification_requests as r
    where r.user_id = v_uid and r.status = 'draft'
      and r.upload_batch_id = v_batch and r.challenge_expires_at > now()
      and private.verification_slot_allowed(
        'pharmacy',r.applicant_relation,v_slot
      )
  ) or exists (
    select 1 from public.consultant_verification_requests as r
    where r.user_id = v_uid and r.status = 'draft'
      and r.upload_batch_id = v_batch and r.challenge_expires_at > now()
      and private.verification_slot_allowed('consultant',null,v_slot)
  );
end;
$$;
revoke all on function private.can_upload_verification_file(text,text)
  from public,anon,authenticated;
grant execute on function private.can_upload_verification_file(text,text)
  to authenticated;

create or replace function private.can_admin_read_verification_file(
  p_bucket_id text,p_object_name text
) returns boolean language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_user_id uuid;
  v_batch uuid;
  v_slot text;
begin
  if not private.is_verification_admin() then return false; end if;
  if p_bucket_id <> 'pharmacist-verification'
     or p_object_name !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(card-front|card-back|selfie|certificate|id-front|id-back|license|facade|authorization|bar-front|bar-back|proof)[.]jpg$' then
    return false;
  end if;
  v_user_id := split_part(p_object_name,'/',1)::uuid;
  v_batch := split_part(p_object_name,'/',2)::uuid;
  v_slot := split_part(p_object_name,'/',3);
  return exists (
    select 1 from public.verification_requests as r
    where r.user_id = v_user_id and r.upload_batch_id = v_batch
      and r.status = 'pending'
      and private.verification_lease_active(r.claimed_by,r.claimed_at,v_uid)
      and private.verification_slot_allowed(
        'practitioner',r.document_type,v_slot
      )
  ) or exists (
    select 1 from public.pharmacy_verification_requests as r
    where r.user_id = v_user_id and r.upload_batch_id = v_batch
      and r.status = 'pending'
      and private.verification_lease_active(r.claimed_by,r.claimed_at,v_uid)
      and private.verification_slot_allowed(
        'pharmacy',r.applicant_relation,v_slot
      )
  ) or exists (
    select 1 from public.consultant_verification_requests as r
    where r.user_id = v_user_id and r.upload_batch_id = v_batch
      and r.status = 'pending'
      and private.verification_lease_active(r.claimed_by,r.claimed_at,v_uid)
      and private.verification_slot_allowed('consultant',null,v_slot)
  );
end;
$$;
revoke all on function private.can_admin_read_verification_file(text,text)
  from public,anon,authenticated;
grant execute on function private.can_admin_read_verification_file(text,text)
  to authenticated;

create or replace function private.list_purgeable_verification_files(
  p_limit integer default 100
) returns setof text language sql stable security definer set search_path = '' as $$
  select o.name from storage.objects as o
  where o.bucket_id = 'pharmacist-verification'
    and not exists (
      select 1 from public.verification_requests as r
      where o.name in (
        r.user_id::text || '/' || r.upload_batch_id::text || '/card-front.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/card-back.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/selfie.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/certificate.jpg'
      ) and (r.status = 'pending' or (r.status = 'draft'
        and r.challenge_expires_at > now() - interval '1 hour'))
    )
    and not exists (
      select 1 from public.pharmacy_verification_requests as r
      where o.name in (
        r.user_id::text || '/' || r.upload_batch_id::text || '/id-front.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/id-back.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/license.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/facade.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/authorization.jpg'
      ) and (r.status = 'pending' or (r.status = 'draft'
        and r.challenge_expires_at > now() - interval '1 hour'))
    )
    and not exists (
      select 1 from public.consultant_verification_requests as r
      where o.name in (
        r.user_id::text || '/' || r.upload_batch_id::text || '/bar-front.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/bar-back.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/selfie.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/proof.jpg'
      ) and (r.status = 'pending' or (r.status = 'draft'
        and r.challenge_expires_at > now() - interval '1 hour'))
    )
  order by o.name
  limit least(1000,greatest(1,coalesce(p_limit,100)));
$$;
revoke all on function private.list_purgeable_verification_files(integer)
  from public,anon,authenticated,service_role;
grant execute on function private.list_purgeable_verification_files(integer)
  to service_role;

create or replace function private.mark_verification_files_purged(
  p_limit integer default 100
) returns integer language plpgsql security definer set search_path = '' as $$
declare
  v_request record;
  v_count integer := 0;
  v_limit integer := least(500,greatest(1,coalesce(p_limit,100)));
begin
  for v_request in
    with candidates as (
      select 'practitioner'::text as request_type,r.id,r.user_id,
        r.upload_batch_id,coalesce(r.reviewed_at,r.created_at) as sort_at,
        row_number() over (order by coalesce(r.reviewed_at,r.created_at),r.user_id,r.id) as type_row
      from public.verification_requests as r
      where r.status in ('approved','rejected','needs_resubmission')
        and (r.files_deleted_at is null or r.files_deleted_at < r.reviewed_at)
        and not exists (select 1 from storage.objects as o
          where o.bucket_id = 'pharmacist-verification'
            and o.name like r.user_id::text || '/' || r.upload_batch_id::text || '/%')
      union all
      select 'pharmacy',r.id,r.user_id,r.upload_batch_id,
        coalesce(r.reviewed_at,r.created_at),
        row_number() over (order by coalesce(r.reviewed_at,r.created_at),r.user_id,r.id)
      from public.pharmacy_verification_requests as r
      where r.status in ('approved','rejected','needs_resubmission')
        and (r.files_deleted_at is null or r.files_deleted_at < r.reviewed_at)
        and not exists (select 1 from storage.objects as o
          where o.bucket_id = 'pharmacist-verification'
            and o.name like r.user_id::text || '/' || r.upload_batch_id::text || '/%')
      union all
      select 'consultant',r.id,r.user_id,r.upload_batch_id,
        coalesce(r.reviewed_at,r.created_at),
        row_number() over (order by coalesce(r.reviewed_at,r.created_at),r.user_id,r.id)
      from public.consultant_verification_requests as r
      where r.status in ('approved','rejected','needs_resubmission')
        and (r.files_deleted_at is null or r.files_deleted_at < r.reviewed_at)
        and not exists (select 1 from storage.objects as o
          where o.bucket_id = 'pharmacist-verification'
            and o.name like r.user_id::text || '/' || r.upload_batch_id::text || '/%')
    )
    select c.request_type,c.id,c.user_id,c.upload_batch_id
    from candidates as c
    order by c.type_row,c.sort_at,c.request_type,c.user_id,c.id
    limit v_limit
  loop
    perform 1 from public.profiles as p
      where p.id = v_request.user_id for update;
    if v_request.request_type = 'practitioner' then
      perform 1 from public.verification_requests as r
        where r.id = v_request.id for update;
      if exists (select 1 from public.verification_requests as r
        where r.id = v_request.id
          and r.status in ('approved','rejected','needs_resubmission')
          and (r.files_deleted_at is null or r.files_deleted_at < r.reviewed_at)
          and r.upload_batch_id = v_request.upload_batch_id
          and not exists (select 1 from storage.objects as o
            where o.bucket_id = 'pharmacist-verification'
              and o.name like r.user_id::text || '/' || r.upload_batch_id::text || '/%')) then
        update public.verification_requests as r set files_deleted_at = now()
          where r.id = v_request.id;
        insert into public.verification_audit(request_id,actor_id,action)
          values(v_request.id,'00000000-0000-0000-0000-000000000000','files_purged');
        v_count := v_count + 1;
      end if;
    elsif v_request.request_type = 'pharmacy' then
      perform 1 from public.pharmacy_verification_requests as r
        where r.id = v_request.id for update;
      if exists (select 1 from public.pharmacy_verification_requests as r
        where r.id = v_request.id
          and r.status in ('approved','rejected','needs_resubmission')
          and (r.files_deleted_at is null or r.files_deleted_at < r.reviewed_at)
          and r.upload_batch_id = v_request.upload_batch_id
          and not exists (select 1 from storage.objects as o
            where o.bucket_id = 'pharmacist-verification'
              and o.name like r.user_id::text || '/' || r.upload_batch_id::text || '/%')) then
        update public.pharmacy_verification_requests as r
          set files_deleted_at = now() where r.id = v_request.id;
        insert into public.pharmacy_verification_audit(request_id,actor_id,action)
          values(v_request.id,'00000000-0000-0000-0000-000000000000','files_purged');
        v_count := v_count + 1;
      end if;
    else
      perform 1 from public.consultant_verification_requests as r
        where r.id = v_request.id for update;
      if exists (select 1 from public.consultant_verification_requests as r
        where r.id = v_request.id
          and r.status in ('approved','rejected','needs_resubmission')
          and (r.files_deleted_at is null or r.files_deleted_at < r.reviewed_at)
          and r.upload_batch_id = v_request.upload_batch_id
          and not exists (select 1 from storage.objects as o
            where o.bucket_id = 'pharmacist-verification'
              and o.name like r.user_id::text || '/' || r.upload_batch_id::text || '/%')) then
        update public.consultant_verification_requests as r
          set files_deleted_at = now() where r.id = v_request.id;
        insert into public.consultant_verification_audit(request_id,actor_id,action)
          values(v_request.id,'00000000-0000-0000-0000-000000000000','files_purged');
        v_count := v_count + 1;
      end if;
    end if;
  end loop;
  return v_count;
end;
$$;
revoke all on function private.mark_verification_files_purged(integer)
  from public,anon,authenticated,service_role;
grant execute on function private.mark_verification_files_purged(integer)
  to service_role;

alter table public.notifications drop constraint notifications_event_type_check;
alter table public.notifications add constraint notifications_event_type_check
  check (event_type in (
    'new_application','application_status_changed',
    'practitioner_verification_decided','pharmacy_verification_decided',
    'consultant_verification_decided','urgent_request_new',
    'urgent_payment_confirmed','urgent_response_received',
    'urgent_response_chosen','urgent_response_not_chosen',
    'urgent_request_cancelled','urgent_request_expired'
  ));

create function private.notify_consultant_verification_decided()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid;
begin
  if new.action not in ('approved','rejected','needs_resubmission') then
    return new;
  end if;
  select r.user_id into v_user_id
  from public.consultant_verification_requests as r
  where r.id = new.request_id;
  if v_user_id is not null then
    -- Inbox-only until the unchanged push Edge Function supports this new
    -- event in its exhaustive localized-copy map.
    insert into public.notifications as n (
      user_id,event_type,entity_id,event_key,data,push_enqueued
    ) values (
      v_user_id,'consultant_verification_decided',new.request_id,
      'consultant-verification-audit:' || new.id::text,
      jsonb_build_object('status',new.action),false
    ) on conflict (event_key) do nothing;
  end if;
  return new;
end;
$$;
revoke all on function private.notify_consultant_verification_decided()
  from public,anon,authenticated,service_role;
create trigger notify_consultant_verification_decided
  after insert on public.consultant_verification_audit
  for each row execute function private.notify_consultant_verification_decided();

-- Refactor the mature start RPCs onto the same attempt/challenge helper. All
-- validation, resume semantics, error precedence, and result signatures stay
-- unchanged.
create or replace function private.start_verification(
  p_document_type text,p_registration_number text,p_branch_id smallint,
  p_claimed_expiry_date date,p_claimed_expiry_year integer,
  p_consent boolean,p_renew boolean default false
) returns table (
  request_id uuid,challenge_code text,challenge_expires_at timestamptz,
  upload_batch_id uuid
) language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_profile public.profiles%rowtype;
  v_role text;
  v_kind text;
  v_registration_number text;
  v_expiry_date date;
  v_request public.verification_requests%rowtype;
  v_has_request boolean := false;
  v_issue record;
  v_now timestamptz := now();
  v_cairo_today date := (now() at time zone 'Africa/Cairo')::date;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select * into v_profile from public.profiles
    where id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if p_document_type = 'syndicate_card' then
    v_kind := 'pharmacist';
  elsif p_document_type in ('intern_card','enrollment_certificate') then
    v_kind := 'intern';
  else raise exception 'invalid_document_type'; end if;
  select ur.role into v_role from public.user_roles as ur
    where ur.user_id = v_uid and ur.role = v_kind limit 1;
  if v_role is null then raise exception 'wrong_role'; end if;
  if v_profile.verification_status = 'verified' then
    raise exception 'already_verified';
  end if;
  if p_consent is distinct from true then raise exception 'consent_required'; end if;
  if v_kind = 'pharmacist' then
    if p_registration_number is null then
      raise exception 'invalid_registration_number';
    end if;
    v_registration_number := private.normalize_verification_registration_number(
      p_registration_number
    );
    if p_branch_id is null or not exists (
      select 1 from public.syndicate_branches
      where id = p_branch_id and is_active = true
    ) then raise exception 'unknown_reference'; end if;
    if p_claimed_expiry_date is null or p_claimed_expiry_year is not null then
      raise exception 'invalid_expiry';
    end if;
    v_expiry_date := p_claimed_expiry_date;
  else
    if p_registration_number is not null then
      raise exception 'invalid_registration_number';
    end if;
    if p_branch_id is not null then raise exception 'unknown_reference'; end if;
    if p_claimed_expiry_date is not null or p_claimed_expiry_year is null then
      raise exception 'invalid_expiry';
    end if;
    if p_claimed_expiry_year < extract(year from v_cairo_today)::integer
       or p_claimed_expiry_year > extract(year from v_cairo_today)::integer + 15 then
      raise exception 'invalid_expiry';
    end if;
    v_expiry_date := make_date(p_claimed_expiry_year,12,31);
  end if;
  if v_expiry_date < v_cairo_today
     or v_expiry_date > (v_cairo_today + interval '15 years')::date then
    raise exception 'invalid_expiry';
  end if;
  select * into v_request from public.verification_requests
    where user_id = v_uid
      and status in ('draft','pending','needs_resubmission') for update;
  v_has_request := found;
  if v_has_request and v_request.status = 'pending' then
    raise exception 'request_pending';
  end if;
  if v_has_request and v_request.status = 'draft'
     and v_request.challenge_expires_at > v_now and p_renew is false then
    return query select v_request.id,v_request.challenge_code,
      v_request.challenge_expires_at,v_request.upload_batch_id;
    return;
  end if;
  select * into v_issue
  from private.issue_verification_challenge(v_uid,v_now);
  if v_has_request and v_request.status in ('draft','needs_resubmission') then
    update public.verification_requests as vr set
      kind = v_kind,document_type = p_document_type,
      registration_number = v_registration_number,branch_id = p_branch_id,
      claimed_expiry_date = v_expiry_date,
      upload_batch_id = v_issue.upload_batch_id,
      challenge_code = v_issue.challenge_code,
      challenge_expires_at = v_issue.challenge_expires_at,
      consented_at = v_now,submitted_at = null,submitted_full_name = null,
      files_deleted_at = null,status = 'draft'
    where vr.id = v_request.id
    returning vr.id,vr.challenge_code,vr.challenge_expires_at,vr.upload_batch_id
      into request_id,challenge_code,challenge_expires_at,upload_batch_id;
  else
    insert into public.verification_requests as vr (
      user_id,kind,document_type,status,registration_number,branch_id,
      claimed_expiry_date,upload_batch_id,challenge_code,
      challenge_expires_at,consented_at
    ) values (
      v_uid,v_kind,p_document_type,'draft',v_registration_number,p_branch_id,
      v_expiry_date,v_issue.upload_batch_id,v_issue.challenge_code,
      v_issue.challenge_expires_at,v_now
    ) returning vr.id,vr.challenge_code,vr.challenge_expires_at,vr.upload_batch_id
      into request_id,challenge_code,challenge_expires_at,upload_batch_id;
  end if;
  return next;
end;
$$;
revoke all on function private.start_verification(
  text,text,smallint,date,integer,boolean,boolean
) from public,anon,authenticated;
grant execute on function private.start_verification(
  text,text,smallint,date,integer,boolean,boolean
) to authenticated;

create or replace function private.start_pharmacy_verification(
  p_pharmacy_id uuid,p_applicant_relation text,p_applicant_id_type text,
  p_applicant_full_name text,p_consent boolean,p_renew boolean default false
) returns table (
  request_id uuid,challenge_code text,challenge_expires_at timestamptz,
  upload_batch_id uuid
) language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_profile public.profiles%rowtype;
  v_pharmacy public.pharmacies%rowtype;
  v_request public.pharmacy_verification_requests%rowtype;
  v_has_request boolean := false;
  v_name text;
  v_issue record;
  v_now timestamptz := now();
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select p.* into v_profile from public.profiles as p
    where p.id = v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  select p.* into v_pharmacy from public.pharmacies as p
    where p.id = p_pharmacy_id for update;
  if not found or v_pharmacy.owner_id <> v_uid then
    raise exception 'pharmacy_not_found';
  end if;
  if not exists (select 1 from public.user_roles as ur
    where ur.user_id = v_uid and ur.role = 'pharmacy_owner') then
    raise exception 'wrong_role';
  end if;
  if p_consent is distinct from true then raise exception 'consent_required'; end if;
  if v_pharmacy.status = 'verified' then raise exception 'already_verified'; end if;
  if p_applicant_relation is null or p_applicant_relation not in
    ('license_holder','manager','lessee_partner') then
    raise exception 'invalid_applicant_relation';
  end if;
  if p_applicant_id_type is null or p_applicant_id_type not in
    ('syndicate_card','national_id') then raise exception 'invalid_id_type'; end if;
  v_name := private.validate_personal_name(p_applicant_full_name);
  select r.* into v_request from public.pharmacy_verification_requests as r
    where r.pharmacy_id = p_pharmacy_id
      and r.status in ('draft','pending','needs_resubmission') for update;
  v_has_request := found;
  if v_has_request and v_request.status = 'pending' then
    raise exception 'request_pending';
  end if;
  if v_has_request and v_request.status = 'draft'
     and v_request.challenge_expires_at > v_now and p_renew is false then
    return query select v_request.id,v_request.challenge_code,
      v_request.challenge_expires_at,v_request.upload_batch_id;
    return;
  end if;
  select * into v_issue
  from private.issue_verification_challenge(v_uid,v_now);
  if v_has_request then
    update public.pharmacy_verification_requests as r set
      user_id = v_uid,applicant_relation = p_applicant_relation,
      applicant_id_type = p_applicant_id_type,applicant_full_name = v_name,
      status = 'draft',upload_batch_id = v_issue.upload_batch_id,
      challenge_code = v_issue.challenge_code,
      challenge_expires_at = v_issue.challenge_expires_at,
      consented_at = v_now,submitted_at = null,submitted_data = null,
      claimed_by = null,claimed_at = null,reviewed_by = null,reviewed_at = null,
      reason_code = null,files_deleted_at = null
    where r.id = v_request.id
    returning r.id,r.challenge_code,r.challenge_expires_at,r.upload_batch_id
      into request_id,challenge_code,challenge_expires_at,upload_batch_id;
  else
    insert into public.pharmacy_verification_requests as r (
      pharmacy_id,user_id,applicant_relation,applicant_id_type,
      applicant_full_name,upload_batch_id,challenge_code,
      challenge_expires_at,consented_at
    ) values (
      p_pharmacy_id,v_uid,p_applicant_relation,p_applicant_id_type,v_name,
      v_issue.upload_batch_id,v_issue.challenge_code,
      v_issue.challenge_expires_at,v_now
    ) returning r.id,r.challenge_code,r.challenge_expires_at,r.upload_batch_id
      into request_id,challenge_code,challenge_expires_at,upload_batch_id;
  end if;
  return next;
end;
$$;
revoke all on function private.start_pharmacy_verification(
  uuid,text,text,text,boolean,boolean
) from public,anon,authenticated;
grant execute on function private.start_pharmacy_verification(
  uuid,text,text,text,boolean,boolean
) to authenticated;
