-- Existing own-draft SELECT policy, if manually applied, remains restricted to its owner.
create function private.can_admin_read_verification_file(
  p_bucket_id text, p_object_name text
)
returns boolean language plpgsql stable security definer set search_path = '' as $$
declare v_user_id uuid; v_batch_id uuid;
begin
  if not private.is_verification_admin() then return false; end if;
  if p_bucket_id <> 'pharmacist-verification' or p_object_name !~
    '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(card-front|card-back|selfie|certificate)[.]jpg$' then
    return false;
  end if;
  v_user_id := split_part(p_object_name, '/', 1)::uuid;
  v_batch_id := split_part(p_object_name, '/', 2)::uuid;
  return exists (
    select 1 from public.verification_requests r
    where r.user_id = v_user_id and r.upload_batch_id = v_batch_id
      and r.status = 'pending' and r.claimed_by = (select auth.uid())
      and r.claimed_at > now() - interval '20 minutes'
  );
end;
$$;
revoke all on function private.can_admin_read_verification_file(text,text)
  from public, anon, authenticated;
grant execute on function private.can_admin_read_verification_file(text,text)
  to authenticated;
grant select on storage.objects to authenticated;
create policy verification_objects_select_claimed_admin
  on storage.objects for select to authenticated
  using (private.can_admin_read_verification_file(bucket_id, name));
