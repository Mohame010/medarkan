-- SQL coordination only. Storage API must delete objects before marking.
grant usage on schema private to service_role;

create function private.list_purgeable_verification_files(p_limit integer default 100)
returns setof text language sql stable security definer set search_path = '' as $$
  select o.name from storage.objects o
  where o.bucket_id = 'pharmacist-verification'
    and not exists (
      select 1 from public.verification_requests r
      where o.name in (
        r.user_id::text || '/' || r.upload_batch_id::text || '/card-front.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/card-back.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/selfie.jpg',
        r.user_id::text || '/' || r.upload_batch_id::text || '/certificate.jpg'
      )
        and (r.status = 'pending' or
          (r.status = 'draft' and
           r.challenge_expires_at > now() - interval '1 hour'))
    )
  order by o.name
  limit least(1000, greatest(1, coalesce(p_limit, 100)));
$$;
revoke all on function private.list_purgeable_verification_files(integer)
  from public, anon, authenticated;
grant execute on function private.list_purgeable_verification_files(integer) to service_role;
create function public.list_purgeable_verification_files(p_limit integer default 100)
returns setof text language sql security invoker set search_path = '' as $$
  select * from private.list_purgeable_verification_files(p_limit);
$$;
revoke all on function public.list_purgeable_verification_files(integer)
  from public, anon, authenticated;
grant execute on function public.list_purgeable_verification_files(integer) to service_role;

create function private.mark_verification_files_purged()
returns integer language plpgsql security definer set search_path = '' as $$
declare v_request record; v_count integer := 0;
begin
  for v_request in
    select r.id, r.user_id, r.upload_batch_id
    from public.verification_requests r
    where r.status in ('approved', 'rejected', 'needs_resubmission')
      and r.files_deleted_at is null
    order by r.user_id, r.id
  loop
    -- Match mutating RPC lock order and recheck after locking.
    perform 1 from public.profiles p where p.id = v_request.user_id for update;
    perform 1 from public.verification_requests r
      where r.id = v_request.id for update;
    if exists (
      select 1 from public.verification_requests r where r.id = v_request.id
        and r.status in ('approved', 'rejected', 'needs_resubmission')
        and r.files_deleted_at is null
        and r.upload_batch_id = v_request.upload_batch_id
        and not exists (
          select 1 from storage.objects o
          where o.bucket_id = 'pharmacist-verification'
            and o.name like r.user_id::text || '/' || r.upload_batch_id::text || '/%'
        )
    ) then
      update public.verification_requests r set files_deleted_at = now()
        where r.id = v_request.id;
      insert into public.verification_audit (request_id, actor_id, action)
        values (v_request.id, '00000000-0000-0000-0000-000000000000', 'files_purged');
      v_count := v_count + 1;
    end if;
  end loop;
  return v_count;
end;
$$;
revoke all on function private.mark_verification_files_purged()
  from public, anon, authenticated;
grant execute on function private.mark_verification_files_purged() to service_role;
create function public.mark_verification_files_purged()
returns integer language sql security invoker set search_path = '' as $$
  select private.mark_verification_files_purged();
$$;
revoke all on function public.mark_verification_files_purged()
  from public, anon, authenticated;
grant execute on function public.mark_verification_files_purged() to service_role;
