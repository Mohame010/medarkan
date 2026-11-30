-- Step 7a: extend verification Storage helpers and purge bookkeeping.

create or replace function private.can_upload_verification_file(
  p_bucket_id text, p_object_name text
) returns boolean language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_batch uuid; v_slot text;
begin
  if v_uid is null or p_bucket_id <> 'pharmacist-verification'
     or p_object_name !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(card-front|card-back|selfie|certificate|id-front|id-back|license|facade|authorization)[.]jpg$'
     or split_part(p_object_name, '/', 1) <> v_uid::text then
    return false;
  end if;
  v_batch := split_part(p_object_name, '/', 2)::uuid;
  v_slot := split_part(p_object_name, '/', 3);
  return exists (
    select 1 from public.verification_requests r
    where r.user_id = v_uid and r.status = 'draft'
      and r.upload_batch_id = v_batch and r.challenge_expires_at > now()
      and ((r.document_type in ('syndicate_card', 'intern_card')
            and v_slot in ('card-front.jpg','card-back.jpg','selfie.jpg'))
        or (r.document_type = 'enrollment_certificate'
            and v_slot in ('certificate.jpg','selfie.jpg')))
  ) or exists (
    select 1 from public.pharmacy_verification_requests r
    where r.user_id = v_uid and r.status = 'draft'
      and r.upload_batch_id = v_batch and r.challenge_expires_at > now()
      and (v_slot in ('id-front.jpg','id-back.jpg','license.jpg','facade.jpg')
        or (v_slot = 'authorization.jpg' and r.applicant_relation = 'lessee_partner'))
  );
end;
$$;

create or replace function private.can_admin_read_verification_file(
  p_bucket_id text, p_object_name text
) returns boolean language plpgsql stable security definer set search_path = '' as $$
declare v_user_id uuid; v_batch_id uuid; v_slot text;
begin
  if not private.is_verification_admin() then return false; end if;
  if p_bucket_id <> 'pharmacist-verification' or p_object_name !~
    '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(card-front|card-back|selfie|certificate|id-front|id-back|license|facade|authorization)[.]jpg$' then
    return false;
  end if;
  v_user_id := split_part(p_object_name, '/', 1)::uuid;
  v_batch_id := split_part(p_object_name, '/', 2)::uuid;
  v_slot := split_part(p_object_name, '/', 3);
  return exists (
    select 1 from public.verification_requests r
    where r.user_id = v_user_id and r.upload_batch_id = v_batch_id
      and r.status = 'pending' and r.claimed_by = (select auth.uid())
      and r.claimed_at > now() - interval '20 minutes'
      and ((r.document_type in ('syndicate_card', 'intern_card')
            and v_slot in ('card-front.jpg','card-back.jpg','selfie.jpg'))
        or (r.document_type = 'enrollment_certificate'
            and v_slot in ('certificate.jpg','selfie.jpg')))
  ) or exists (
    select 1 from public.pharmacy_verification_requests r
    where r.user_id = v_user_id and r.upload_batch_id = v_batch_id
      and r.status = 'pending' and r.claimed_by = (select auth.uid())
      and r.claimed_at > now() - interval '20 minutes'
      and (v_slot in ('id-front.jpg','id-back.jpg','license.jpg','facade.jpg')
        or (v_slot = 'authorization.jpg' and r.applicant_relation = 'lessee_partner'))
  );
end;
$$;

create or replace function private.list_purgeable_verification_files(
  p_limit integer default 100
) returns setof text language sql stable security definer set search_path = '' as $$
  select o.name from storage.objects o
  where o.bucket_id = 'pharmacist-verification'
    and not exists (
      select 1 from public.verification_requests r
      where o.name in (
        r.user_id::text || '/' || r.upload_batch_id::text || '/card-front.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/card-back.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/selfie.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/certificate.jpg'
      ) and (r.status = 'pending' or (r.status = 'draft'
        and r.challenge_expires_at > now() - interval '1 hour'))
    )
    and not exists (
      select 1 from public.pharmacy_verification_requests r
      where o.name in (
        r.user_id::text || '/' || r.upload_batch_id::text || '/id-front.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/id-back.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/license.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/facade.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/authorization.jpg'
      ) and (r.status = 'pending' or (r.status = 'draft'
        and r.challenge_expires_at > now() - interval '1 hour'))
    )
  order by o.name
  limit least(1000, greatest(1, coalesce(p_limit, 100)));
$$;

create or replace function private.mark_verification_files_purged(
  p_limit integer default 100
) returns integer language plpgsql security definer set search_path = '' as $$
declare
  v_request record; v_count integer := 0;
  v_limit integer := least(500, greatest(1, coalesce(p_limit, 100)));
begin
  -- row_number interleaves both request types; the total is still bounded by p_limit.
  -- With both types present and p_limit >= 2, each receives capacity.
  for v_request in
    with candidates as (
      select 'practitioner'::text as request_type, r.id, r.user_id,
        r.upload_batch_id, coalesce(r.reviewed_at, r.created_at) as sort_at,
        row_number() over (order by coalesce(r.reviewed_at, r.created_at), r.user_id, r.id) as type_row
      from public.verification_requests r
      where r.status in ('approved', 'rejected', 'needs_resubmission')
        and (r.files_deleted_at is null or r.files_deleted_at < r.reviewed_at)
        and not exists (select 1 from storage.objects o
          where o.bucket_id = 'pharmacist-verification'
            and o.name like r.user_id::text || '/' || r.upload_batch_id::text || '/%')
      union all
      select 'pharmacy'::text, r.id, r.user_id, r.upload_batch_id,
        coalesce(r.reviewed_at, r.created_at),
        row_number() over (order by coalesce(r.reviewed_at, r.created_at), r.user_id, r.id)
      from public.pharmacy_verification_requests r
      where r.status in ('approved', 'rejected', 'needs_resubmission')
        and (r.files_deleted_at is null or r.files_deleted_at < r.reviewed_at)
        and not exists (select 1 from storage.objects o
          where o.bucket_id = 'pharmacist-verification'
            and o.name like r.user_id::text || '/' || r.upload_batch_id::text || '/%')
    )
    select c.request_type, c.id, c.user_id, c.upload_batch_id
    from candidates c
    order by c.type_row, c.sort_at, c.request_type, c.user_id, c.id
    limit v_limit
  loop
    -- Purge marking intentionally locks no pharmacy row: profile, then request.
    perform 1 from public.profiles p where p.id = v_request.user_id for update;
    if v_request.request_type = 'practitioner' then
      perform 1 from public.verification_requests r
        where r.id = v_request.id for update;
      if exists (select 1 from public.verification_requests r
        where r.id = v_request.id
          and r.status in ('approved', 'rejected', 'needs_resubmission')
          and (r.files_deleted_at is null or r.files_deleted_at < r.reviewed_at)
          and r.upload_batch_id = v_request.upload_batch_id
          and not exists (select 1 from storage.objects o
            where o.bucket_id = 'pharmacist-verification'
              and o.name like r.user_id::text || '/' || r.upload_batch_id::text || '/%')) then
        update public.verification_requests as r set files_deleted_at = now()
          where r.id = v_request.id;
        insert into public.verification_audit (request_id, actor_id, action)
          values (v_request.id, '00000000-0000-0000-0000-000000000000', 'files_purged');
        v_count := v_count + 1;
      end if;
    else
      perform 1 from public.pharmacy_verification_requests r
        where r.id = v_request.id for update;
      if exists (select 1 from public.pharmacy_verification_requests r
        where r.id = v_request.id
          and r.status in ('approved', 'rejected', 'needs_resubmission')
          and (r.files_deleted_at is null or r.files_deleted_at < r.reviewed_at)
          and r.upload_batch_id = v_request.upload_batch_id
          and not exists (select 1 from storage.objects o
            where o.bucket_id = 'pharmacist-verification'
              and o.name like r.user_id::text || '/' || r.upload_batch_id::text || '/%')) then
        update public.pharmacy_verification_requests as r set files_deleted_at = now()
          where r.id = v_request.id;
        insert into public.pharmacy_verification_audit (request_id, actor_id, action)
          values (v_request.id, '00000000-0000-0000-0000-000000000000', 'files_purged');
        v_count := v_count + 1;
      end if;
    end if;
  end loop;
  return v_count;
end;
$$;
