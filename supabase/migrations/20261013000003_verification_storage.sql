-- Step 5a: private practitioner verification Storage bucket and policies.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'pharmacist-verification',
  'pharmacist-verification',
  false,
  3145728,
  array['image/jpeg']::text[]
)
on conflict (id) do update
set name = excluded.name,
    public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

create or replace function private.can_upload_verification_file(
  p_bucket_id text,
  p_object_name text
)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_batch uuid;
  v_slot text;
begin
  if v_uid is null
     or p_bucket_id <> 'pharmacist-verification'
     or p_object_name !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(card-front|card-back|selfie|certificate)\.jpg$'
     or split_part(p_object_name, '/', 1) <> v_uid::text then
    return false;
  end if;

  v_batch := split_part(p_object_name, '/', 2)::uuid;
  v_slot := split_part(p_object_name, '/', 3);

  return exists (
    select 1
    from public.verification_requests vr
    where vr.user_id = v_uid
      and vr.status = 'draft'
      and vr.upload_batch_id = v_batch
      and vr.challenge_expires_at > now()
      and v_slot in (
        'card-front.jpg', 'card-back.jpg', 'selfie.jpg', 'certificate.jpg'
      )
      and (
        (vr.document_type in ('syndicate_card', 'intern_card')
         and v_slot in (
           'card-front.jpg', 'card-back.jpg', 'selfie.jpg'
         ))
        or
        (vr.document_type = 'enrollment_certificate'
         and v_slot in ('certificate.jpg', 'selfie.jpg'))
      )
  );
end;
$$;

revoke all on function private.can_upload_verification_file(text, text)
  from public, anon;
grant execute on function private.can_upload_verification_file(text, text)
  to authenticated;

revoke select, insert, update, delete on storage.objects from anon;
revoke select, update, delete on storage.objects from authenticated;
grant insert on storage.objects to authenticated;

create policy verification_objects_insert_own_draft
  on storage.objects
  for insert to authenticated
  with check (private.can_upload_verification_file(bucket_id, name));

-- No client SELECT or DELETE policy is created initially. If the documented
-- disposable-user API test proves that Storage requires SELECT for new uploads,
-- the manual procedure supplies the narrow fallback SELECT policy.
