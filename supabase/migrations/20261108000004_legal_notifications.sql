-- Step 14d: legal consultation events on the existing notification outbox.

alter table public.notification_preferences
  add column legal_requests_push boolean not null default true,
  add column legal_updates_push boolean not null default true;

alter table public.notifications
  add column render_variant text check (render_variant is null or render_variant='urgent');
alter table public.notifications drop constraint notifications_event_type_check;
alter table public.notifications add constraint notifications_event_type_check check (event_type in (
  'new_application','application_status_changed',
  'practitioner_verification_decided','pharmacy_verification_decided',
  'consultant_verification_decided','urgent_request_new','urgent_payment_confirmed',
  'urgent_response_received','urgent_response_chosen','urgent_response_not_chosen',
  'urgent_request_cancelled','urgent_request_expired',
  'legal_request_new','legal_direct_inquiry','legal_proposal_received',
  'legal_proposal_chosen','legal_proposal_not_chosen','legal_request_cancelled',
  'legal_request_expired','legal_review_received'
));

create table public.legal_notification_daily_usage (
  user_id uuid not null references auth.users(id) on delete cascade,
  usage_date date not null,
  push_count integer not null default 0 check (push_count between 0 and 5),
  updated_at timestamptz not null default now(),
  primary key(user_id,usage_date)
);
create index idx_legal_notification_daily_usage_date
  on public.legal_notification_daily_usage(usage_date,user_id);
alter table public.legal_notification_daily_usage enable row level security;
revoke all on public.legal_notification_daily_usage
  from public,anon,authenticated,service_role;

drop function public.get_my_notification_preferences();
drop function private.get_my_notification_preferences();
create function private.get_my_notification_preferences()
returns table(
  push_enabled boolean,new_application_push boolean,
  application_status_push boolean,verification_push boolean,
  urgent_requests_push boolean,legal_requests_push boolean,
  legal_updates_push boolean
) language plpgsql stable security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  return query select coalesce(p.push_enabled,true),coalesce(p.new_application_push,true),
    coalesce(p.application_status_push,true),coalesce(p.verification_push,true),
    coalesce(p.urgent_requests_push,true),coalesce(p.legal_requests_push,true),
    coalesce(p.legal_updates_push,true)
  from (values(v_uid)) caller(user_id)
  left join public.notification_preferences p on p.user_id=caller.user_id;
end;
$$;
revoke all on function private.get_my_notification_preferences()
  from public,anon,authenticated;
grant execute on function private.get_my_notification_preferences() to authenticated;

create function public.get_my_notification_preferences()
returns table(
  push_enabled boolean,new_application_push boolean,
  application_status_push boolean,verification_push boolean,
  urgent_requests_push boolean,legal_requests_push boolean,
  legal_updates_push boolean
) language sql stable set search_path='' as $$
  select * from private.get_my_notification_preferences();
$$;
revoke all on function public.get_my_notification_preferences()
  from public,anon,authenticated;
grant execute on function public.get_my_notification_preferences() to authenticated;

-- Keep the established five-argument RPC available to older clients. It does
-- not overwrite the two legal preference columns on an existing row.
create or replace function private.update_my_notification_preferences(
  p_push_enabled boolean,p_new_application_push boolean,
  p_application_status_push boolean,p_verification_push boolean,
  p_urgent_requests_push boolean
) returns void language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if p_push_enabled is null or p_new_application_push is null
    or p_application_status_push is null or p_verification_push is null
    or p_urgent_requests_push is null then raise exception 'invalid_preferences'; end if;
  insert into public.notification_preferences(
    user_id,push_enabled,new_application_push,application_status_push,
    verification_push,urgent_requests_push
  ) values(v_uid,p_push_enabled,p_new_application_push,p_application_status_push,
    p_verification_push,p_urgent_requests_push)
  on conflict(user_id) do update set push_enabled=excluded.push_enabled,
    new_application_push=excluded.new_application_push,
    application_status_push=excluded.application_status_push,
    verification_push=excluded.verification_push,
    urgent_requests_push=excluded.urgent_requests_push;
end;
$$;
revoke all on function private.update_my_notification_preferences(boolean,boolean,boolean,boolean,boolean)
  from public,anon,authenticated;
grant execute on function private.update_my_notification_preferences(boolean,boolean,boolean,boolean,boolean)
  to authenticated;

create function private.update_my_notification_preferences(
  p_push_enabled boolean,p_new_application_push boolean,
  p_application_status_push boolean,p_verification_push boolean,
  p_urgent_requests_push boolean,p_legal_requests_push boolean,
  p_legal_updates_push boolean
) returns void language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if p_push_enabled is null or p_new_application_push is null
    or p_application_status_push is null or p_verification_push is null
    or p_urgent_requests_push is null or p_legal_requests_push is null
    or p_legal_updates_push is null then raise exception 'invalid_preferences'; end if;
  insert into public.notification_preferences(
    user_id,push_enabled,new_application_push,application_status_push,
    verification_push,urgent_requests_push,legal_requests_push,legal_updates_push
  ) values(v_uid,p_push_enabled,p_new_application_push,p_application_status_push,
    p_verification_push,p_urgent_requests_push,p_legal_requests_push,p_legal_updates_push)
  on conflict(user_id) do update set push_enabled=excluded.push_enabled,
    new_application_push=excluded.new_application_push,
    application_status_push=excluded.application_status_push,
    verification_push=excluded.verification_push,
    urgent_requests_push=excluded.urgent_requests_push,
    legal_requests_push=excluded.legal_requests_push,
    legal_updates_push=excluded.legal_updates_push;
end;
$$;
revoke all on function private.update_my_notification_preferences(boolean,boolean,boolean,boolean,boolean,boolean,boolean)
  from public,anon,authenticated;
grant execute on function private.update_my_notification_preferences(boolean,boolean,boolean,boolean,boolean,boolean,boolean)
  to authenticated;

create function public.update_my_notification_preferences(
  p_push_enabled boolean,p_new_application_push boolean,
  p_application_status_push boolean,p_verification_push boolean,
  p_urgent_requests_push boolean,p_legal_requests_push boolean,
  p_legal_updates_push boolean
) returns void language sql set search_path='' as $$
  select private.update_my_notification_preferences(p_push_enabled,p_new_application_push,
    p_application_status_push,p_verification_push,p_urgent_requests_push,
    p_legal_requests_push,p_legal_updates_push);
$$;
revoke all on function public.update_my_notification_preferences(boolean,boolean,boolean,boolean,boolean,boolean,boolean)
  from public,anon,authenticated;
grant execute on function public.update_my_notification_preferences(boolean,boolean,boolean,boolean,boolean,boolean,boolean)
  to authenticated;

create or replace function private.enqueue_notification(
  p_user_id uuid,p_event_type text,p_entity_id uuid,p_event_key text,p_data jsonb
) returns uuid language plpgsql security definer set search_path='' as $$
declare
  v_notification_id uuid; v_push_allowed boolean; v_usage integer; v_token_id uuid;
  v_date date:=(now() at time zone 'Africa/Cairo')::date;
begin
  insert into public.notifications(user_id,event_type,entity_id,event_key,data)
  values(p_user_id,p_event_type,p_entity_id,p_event_key,coalesce(p_data,'{}'::jsonb))
  on conflict(event_key) do nothing returning id into v_notification_id;
  if v_notification_id is null then return null; end if;

  select coalesce(p.push_enabled,true) and case
    when p_event_type='new_application' then coalesce(p.new_application_push,true)
    when p_event_type='application_status_changed' then coalesce(p.application_status_push,true)
    when p_event_type like 'urgent_%' then coalesce(p.urgent_requests_push,true)
    when p_event_type in ('legal_request_new','legal_direct_inquiry') then coalesce(p.legal_requests_push,true)
    when p_event_type like 'legal_%' then coalesce(p.legal_updates_push,true)
    else coalesce(p.verification_push,true) end
  into v_push_allowed from (values(p_user_id)) recipient(user_id)
  left join public.notification_preferences p on p.user_id=recipient.user_id;

  if p_event_type in ('urgent_response_not_chosen','legal_proposal_not_chosen') then
    v_push_allowed:=false;
  end if;
  if p_event_type in ('urgent_response_received','legal_proposal_received') and exists(
    select 1 from public.notifications n where n.user_id=p_user_id
      and n.event_type=p_event_type and n.entity_id=p_entity_id
      and n.push_enqueued and n.created_at>now()-interval '2 minutes'
  ) then v_push_allowed:=false; end if;
  if not v_push_allowed or not exists(select 1 from public.device_tokens t where t.user_id=p_user_id) then
    return v_notification_id;
  end if;

  if p_event_type='new_application' then
    insert into public.notification_push_daily_usage(user_id,usage_date,push_count)
    values(p_user_id,v_date,1) on conflict(user_id,usage_date) do update set
      push_count=public.notification_push_daily_usage.push_count+1,updated_at=now()
      where public.notification_push_daily_usage.push_count<private.notification_daily_cap()
    returning push_count into v_usage;
    if v_usage is null then return v_notification_id; end if;
  elsif p_event_type='urgent_request_new' then
    insert into public.urgent_notification_daily_usage(user_id,usage_date,push_count)
    values(p_user_id,v_date,1) on conflict(user_id,usage_date) do update set
      push_count=public.urgent_notification_daily_usage.push_count+1,updated_at=now()
      where public.urgent_notification_daily_usage.push_count<3
    returning push_count into v_usage;
    if v_usage is null then return v_notification_id; end if;
  elsif p_event_type='legal_request_new' then
    insert into public.legal_notification_daily_usage(user_id,usage_date,push_count)
    values(p_user_id,v_date,1) on conflict(user_id,usage_date) do update set
      push_count=public.legal_notification_daily_usage.push_count+1,updated_at=now()
      where public.legal_notification_daily_usage.push_count<5
    returning push_count into v_usage;
    if v_usage is null then return v_notification_id; end if;
  end if;

  for v_token_id in select t.id from public.device_tokens t
    where t.user_id=p_user_id for key share
  loop
    insert into public.notification_deliveries(notification_id,device_token_id,user_id)
    values(v_notification_id,v_token_id,p_user_id)
    on conflict(notification_id,device_token_id) do nothing;
  end loop;
  update public.notifications n set push_enqueued=true where n.id=v_notification_id
    and exists(select 1 from public.notification_deliveries d where d.notification_id=v_notification_id);
  return v_notification_id;
end;
$$;
revoke all on function private.enqueue_notification(uuid,text,uuid,text,jsonb)
  from public,anon,authenticated,service_role;

create function private.fanout_legal_request_new(p_request_id uuid)
returns integer language plpgsql security definer set search_path='' as $$
declare v_request public.legal_requests%rowtype; v_recipient uuid; v_notification uuid; v_count integer:=0;
begin
  select r.* into v_request from public.legal_requests r where r.id=p_request_id;
  if not found or v_request.status<>'open' or v_request.target_consultant_id is not null then return 0; end if;
  for v_recipient in
    select cp.user_id from public.consultant_profiles cp
    join public.consultant_credentials cc on cc.user_id=cp.user_id
    join public.user_roles ur on ur.user_id=cp.user_id and ur.role='legal_consultant'
    left join public.notification_preferences np on np.user_id=cp.user_id
    where cp.is_listed and not cp.is_suspended
      and cc.expires_on>=(now() at time zone 'Africa/Cairo')::date
      and exists(select 1 from public.consultant_specialties cs
        where cs.user_id=cp.user_id and cs.specialty_code=v_request.category)
      and coalesce(np.push_enabled,true) and coalesce(np.legal_requests_push,true)
    order by (select max(n.created_at) from public.notifications n
      where n.user_id=cp.user_id and n.event_type='legal_request_new') nulls first,cp.user_id
    limit 100
  loop
    v_notification:=private.enqueue_notification(v_recipient,'legal_request_new',v_request.id,
      'legal-request:'||v_request.id::text||':new:'||v_recipient::text,
      jsonb_build_object('request_id',v_request.id::text));
    if v_notification is not null then
      if v_request.urgency='urgent' then
        update public.notifications set render_variant='urgent' where id=v_notification;
      end if;
      v_count:=v_count+1;
    end if;
  end loop;
  return v_count;
end;
$$;
revoke all on function private.fanout_legal_request_new(uuid)
  from public,anon,authenticated,service_role;

drop function public.claim_push_deliveries(integer);
drop function private.claim_push_deliveries(integer);
create function private.claim_push_deliveries(p_limit integer default 50)
returns table(
  delivery_id uuid,notification_id uuid,device_token text,event_type text,
  entity_id uuid,data jsonb,preferred_locale text,attempt integer,
  render_variant text
) language plpgsql security definer set search_path='' as $$
declare v_limit integer:=least(greatest(coalesce(p_limit,50),1),100);
begin
  update public.notification_deliveries d set status='dead',lease_expires_at=null
  where (d.status in ('pending','retry') or
      (d.status='processing' and d.lease_expires_at<=now())) and exists(
    select 1 from public.notifications n join public.urgent_requests u on u.id=n.entity_id
    where n.id=d.notification_id and n.event_type='urgent_request_new'
      and not (u.status='live' and coalesce(u.expires_at>now(),false)
        and u.matched_response_id is null)
  );
  update public.notification_deliveries d set status='dead',lease_expires_at=null
  where d.status='processing' and d.lease_expires_at<=now() and d.attempts>=5;

  return query with candidates as (
    select d.id from public.notification_deliveries d
    where (d.status in ('pending','retry') and d.next_attempt_at<=now())
       or (d.status='processing' and d.lease_expires_at<=now())
    order by d.next_attempt_at,d.id for update skip locked limit v_limit
  ), claimed as (
    update public.notification_deliveries d set status='processing',attempts=d.attempts+1,
      lease_expires_at=now()+interval '5 minutes' from candidates c where d.id=c.id
    returning d.id,d.notification_id,d.device_token_id,d.attempts
  )
  select c.id,c.notification_id,t.token,n.event_type,n.entity_id,n.data,
    coalesce(p.preferred_locale,'ar'),c.attempts::integer,n.render_variant
  from claimed c join public.device_tokens t on t.id=c.device_token_id
  join public.notifications n on n.id=c.notification_id
  left join public.profiles p on p.id=n.user_id order by c.id;
end;
$$;
revoke all on function private.claim_push_deliveries(integer)
  from public,anon,authenticated,service_role;
grant execute on function private.claim_push_deliveries(integer) to service_role;

create function public.claim_push_deliveries(p_limit integer default 50)
returns table(
  delivery_id uuid,notification_id uuid,device_token text,event_type text,
  entity_id uuid,data jsonb,preferred_locale text,attempt integer,
  render_variant text
) language sql set search_path='' as $$
  select * from private.claim_push_deliveries(p_limit);
$$;
revoke all on function public.claim_push_deliveries(integer)
  from public,anon,authenticated,service_role;
grant execute on function public.claim_push_deliveries(integer) to service_role;

create or replace function private.cleanup_old_notifications(p_limit integer default 100)
returns table(deliveries_deleted integer,notifications_deleted integer,usage_deleted integer)
language plpgsql security definer set search_path='' as $$
declare v_limit integer:=least(greatest(coalesce(p_limit,100),1),500); v_legal integer:=0;
begin
  with candidates as (
    select d.id from public.notification_deliveries d
    where d.status in ('sent','dead') and d.updated_at<now()-interval '14 days'
    order by d.updated_at,d.id for update skip locked limit v_limit
  ) delete from public.notification_deliveries d using candidates c where d.id=c.id;
  get diagnostics deliveries_deleted=row_count;

  with candidates as (
    select n.id from public.notifications n where (
      (n.read_at is not null and n.read_at<now()-interval '90 days')
      or n.created_at<now()-interval '180 days')
      and not exists(select 1 from public.notification_deliveries d
        where d.notification_id=n.id and d.status in ('pending','processing','retry'))
    order by n.created_at,n.id for update skip locked limit v_limit
  ) delete from public.notifications n using candidates c where n.id=c.id;
  get diagnostics notifications_deleted=row_count;

  with candidates as (
    select u.user_id,u.usage_date from public.notification_push_daily_usage u
    where u.usage_date<(now() at time zone 'Africa/Cairo')::date-45
    order by u.usage_date,u.user_id for update skip locked limit v_limit
  ) delete from public.notification_push_daily_usage u using candidates c
    where u.user_id=c.user_id and u.usage_date=c.usage_date;
  get diagnostics usage_deleted=row_count;

  with candidates as (
    select u.user_id,u.usage_date from public.legal_notification_daily_usage u
    where u.usage_date<(now() at time zone 'Africa/Cairo')::date-45
    order by u.usage_date,u.user_id for update skip locked limit v_limit
  ) delete from public.legal_notification_daily_usage u using candidates c
    where u.user_id=c.user_id and u.usage_date=c.usage_date;
  get diagnostics v_legal=row_count;
  usage_deleted:=usage_deleted+v_legal;
  return next;
end;
$$;
revoke all on function private.cleanup_old_notifications(integer)
  from public,anon,authenticated,service_role;
grant execute on function private.cleanup_old_notifications(integer) to service_role;

create or replace function public.publish_legal_request(p_request_id uuid)
returns void language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_request public.legal_requests%rowtype;
  v_constants record; v_count integer; v_bad boolean; v_gap boolean;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='pharmacy_owner') then raise exception 'wrong_role'; end if;
  if not exists(select 1 from public.pharmacies p where p.owner_id=v_uid and p.status='verified') then raise exception 'no_verified_pharmacy'; end if;
  select r.* into v_request from public.legal_requests r where r.id=p_request_id and r.owner_id=v_uid for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status<>'draft' then raise exception 'invalid_state'; end if;
  if v_request.pharmacy_id is not null and not exists(select 1 from public.pharmacies p
    where p.id=v_request.pharmacy_id and p.owner_id=v_uid and p.status='verified') then raise exception 'pharmacy_not_found'; end if;
  if v_request.target_consultant_id is not null and not exists(select 1 from public.consultant_profiles cp
    where cp.user_id=v_request.target_consultant_id and cp.is_listed and not cp.is_suspended
      and private.has_current_consultant_credential(cp.user_id)) then raise exception 'unknown_reference'; end if;
  select * into v_constants from private.legal_request_constants();
  if (select count(*) from public.legal_requests r where r.owner_id=v_uid and r.status='open')>=v_constants.owner_open_limit then raise exception 'too_many_open_requests'; end if;
  select count(*)::integer,coalesce(bool_or(coalesce(o.metadata->>'mimetype','')<>'image/jpeg'),false)
    into v_count,v_bad from storage.objects o where o.bucket_id='pharmacist-verification'
    and o.name~('^'||v_uid::text||'/'||v_request.upload_batch_id::text||'/page-[1-8]\.jpg$');
  select exists(select 1 from generate_series(1,8) n where exists(
    select 1 from storage.objects o where o.bucket_id='pharmacist-verification'
      and o.name=v_uid::text||'/'||v_request.upload_batch_id::text||'/page-'||n||'.jpg')
    and exists(select 1 from generate_series(1,n-1) prior where not exists(
      select 1 from storage.objects o where o.bucket_id='pharmacist-verification'
        and o.name=v_uid::text||'/'||v_request.upload_batch_id::text||'/page-'||prior||'.jpg')))
    into v_gap;
  if v_bad or v_gap then raise exception 'missing_files'; end if;
  update public.legal_requests r set status='open',attachment_count=v_count,
    published_at=now(),expires_at=now()+v_constants.open_window where r.id=p_request_id;
  insert into public.legal_request_audit(request_id,actor_id,action,data)
    values(p_request_id,v_uid,'published',jsonb_build_object('attachment_count',v_count));
  if v_request.target_consultant_id is null then
    perform private.fanout_legal_request_new(p_request_id);
  else
    perform private.enqueue_notification(v_request.target_consultant_id,'legal_direct_inquiry',p_request_id,
      'legal-request:'||p_request_id::text||':direct:'||v_request.target_consultant_id::text,
      jsonb_build_object('request_id',p_request_id::text));
  end if;
end;
$$;
revoke all on function public.publish_legal_request(uuid) from public,anon,authenticated;
grant execute on function public.publish_legal_request(uuid) to authenticated;

create or replace function public.cancel_legal_request(p_request_id uuid)
returns void language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_request public.legal_requests%rowtype; v_chosen uuid;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='pharmacy_owner') then raise exception 'wrong_role'; end if;
  select r.* into v_request from public.legal_requests r where r.id=p_request_id and r.owner_id=v_uid for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status not in ('draft','open') then raise exception 'invalid_state'; end if;
  if v_request.status='matched' then
    select p.consultant_id into v_chosen from public.legal_proposals p where p.id=v_request.matched_proposal_id;
  end if;
  update public.legal_requests r set status='cancelled' where r.id=p_request_id;
  update public.legal_proposals p set status='rejected' where p.request_id=p_request_id and p.status='submitted';
  insert into public.legal_request_audit(request_id,actor_id,action) values(p_request_id,v_uid,'cancelled');
  if v_chosen is not null then
    perform private.enqueue_notification(v_chosen,'legal_request_cancelled',p_request_id,
      'legal-request:'||p_request_id::text||':cancelled',jsonb_build_object('request_id',p_request_id::text));
  end if;
end;
$$;
revoke all on function public.cancel_legal_request(uuid) from public,anon,authenticated;
grant execute on function public.cancel_legal_request(uuid) to authenticated;

-- The applied 14c owner RPC intentionally permits only draft/open cancellation.
-- This trigger covers any future or service-authorized matched -> cancelled
-- transition without widening that rule.
create function private.notify_legal_matched_cancellation()
returns trigger language plpgsql security definer set search_path='' as $$
declare v_chosen uuid;
begin
  if old.status='matched' and new.status='cancelled' then
    select p.consultant_id into v_chosen from public.legal_proposals p where p.id=old.matched_proposal_id;
    if v_chosen is not null then
      perform private.enqueue_notification(v_chosen,'legal_request_cancelled',new.id,
        'legal-request:'||new.id::text||':cancelled',jsonb_build_object('request_id',new.id::text));
    end if;
  end if;
  return new;
end;
$$;
revoke all on function private.notify_legal_matched_cancellation()
  from public,anon,authenticated,service_role;
create trigger notify_legal_matched_cancellation after update of status on public.legal_requests
  for each row execute function private.notify_legal_matched_cancellation();

create or replace function public.submit_legal_proposal(
  p_request_id uuid,p_message text,p_consent_share boolean,p_contact_phone text default null
) returns uuid language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_profile public.consultant_profiles%rowtype;
  v_request public.legal_requests%rowtype; v_message text; v_phone text;
  v_request_constants record; v_quota_constants record; v_free_used integer;
  v_source text; v_subscription_id uuid; v_proposal_id uuid;
  v_today date:=(now() at time zone 'Africa/Cairo')::date;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='legal_consultant') then raise exception 'wrong_role'; end if;
  select cp.* into v_profile from public.consultant_profiles cp where cp.user_id=v_uid;
  if not found or not v_profile.is_listed then raise exception 'not_verified'; end if;
  if v_profile.is_suspended then raise exception 'consultant_suspended'; end if;
  if not exists(select 1 from public.consultant_credentials c where c.user_id=v_uid) then raise exception 'not_verified'; end if;
  if exists(select 1 from public.consultant_credentials c where c.user_id=v_uid and c.expires_on<v_today) then raise exception 'credential_expired'; end if;
  if p_consent_share is distinct from true then raise exception 'consent_required'; end if;
  v_message:=private.validate_legal_text(p_message,1,500,'invalid_proposal');
  v_phone:=private.legal_phone(v_uid,p_contact_phone);
  select r.* into v_request from public.legal_requests r where r.id=p_request_id for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.owner_id=v_uid then raise exception 'cannot_propose_own'; end if;
  if v_request.status<>'open' then raise exception 'request_not_open'; end if;
  if v_request.expires_at<=now() then raise exception 'request_expired'; end if;
  if v_request.target_consultant_id is not null and v_request.target_consultant_id<>v_uid then raise exception 'forbidden'; end if;
  if exists(select 1 from public.legal_proposals p where p.request_id=p_request_id and p.consultant_id=v_uid) then raise exception 'already_proposed'; end if;
  if v_request.target_consultant_id is null then
    select * into v_request_constants from private.legal_request_constants();
    if (select count(*) from public.legal_proposals p where p.request_id=p_request_id and p.status='submitted')>=v_request_constants.public_proposal_limit then raise exception 'proposal_limit_reached'; end if;
    select * into v_quota_constants from private.consultant_proposal_constants();
    select count(*)::integer into v_free_used from public.legal_proposals p
      where p.consultant_id=v_uid and p.quota_source='free' and p.created_at>now()-v_quota_constants.free_window;
    if v_free_used<v_quota_constants.free_limit then v_source:='free';
    else
      select s.id into v_subscription_id from public.subscriptions s join public.plans pl on pl.id=s.plan_id
      where s.user_id=v_uid and s.status='active' and s.starts_at<=now() and now()<s.ends_at
        and pl.audience='consultant' and s.proposals_used<s.proposals_limit
      order by s.ends_at,s.id limit 1 for update of s;
      if not found then raise exception 'quota_exhausted'; end if;
      update public.subscriptions s set proposals_used=s.proposals_used+1
        where s.id=v_subscription_id and s.proposals_used<s.proposals_limit;
      if not found then raise exception 'quota_exhausted'; end if;
      v_source:='subscription';
    end if;
  else v_source:='direct'; end if;
  insert into public.legal_proposals(request_id,consultant_id,message,rate_snapshot_piasters,
    consultant_snapshot,consultant_contact_phone,consented_at,quota_source,subscription_id)
  values(p_request_id,v_uid,v_message,v_profile.hourly_rate_piasters,
    private.legal_consultant_snapshot(v_uid),v_phone,now(),v_source,v_subscription_id)
  returning id into v_proposal_id;
  perform private.enqueue_notification(v_request.owner_id,'legal_proposal_received',p_request_id,
    'legal-proposal:'||v_proposal_id::text||':received',jsonb_build_object('request_id',p_request_id::text));
  return v_proposal_id;
exception when unique_violation then raise exception 'already_proposed';
end;
$$;
revoke all on function public.submit_legal_proposal(uuid,text,boolean,text)
  from public,anon,authenticated;
grant execute on function public.submit_legal_proposal(uuid,text,boolean,text) to authenticated;

create or replace function public.choose_legal_proposal(p_proposal_id uuid)
returns void language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_request_id uuid; v_request public.legal_requests%rowtype; v_row record;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='pharmacy_owner') then raise exception 'wrong_role'; end if;
  select p.request_id into v_request_id from public.legal_proposals p where p.id=p_proposal_id;
  if not found then raise exception 'proposal_not_found'; end if;
  select r.* into v_request from public.legal_requests r where r.id=v_request_id and r.owner_id=v_uid for update;
  if not found then raise exception 'proposal_not_found'; end if;
  if v_request.status<>'open' then raise exception 'request_not_open'; end if;
  if v_request.expires_at<=now() then raise exception 'request_expired'; end if;
  perform 1 from public.legal_proposals p where p.id=p_proposal_id
    and p.request_id=v_request_id and p.status='submitted' for update;
  if not found then raise exception 'invalid_proposal'; end if;
  update public.legal_proposals p set status=case when p.id=p_proposal_id then 'chosen' else 'rejected' end
    where p.request_id=v_request_id and p.status='submitted';
  update public.legal_requests r set status='matched',matched_proposal_id=p_proposal_id,matched_at=now()
    where r.id=v_request_id;
  insert into public.legal_request_audit(request_id,actor_id,action,data)
    values(v_request_id,v_uid,'matched',jsonb_build_object('proposal_id',p_proposal_id));
  for v_row in select p.id,p.consultant_id,p.status from public.legal_proposals p
    where p.request_id=v_request_id and p.status in ('chosen','rejected')
  loop
    perform private.enqueue_notification(v_row.consultant_id,
      case when v_row.status='chosen' then 'legal_proposal_chosen' else 'legal_proposal_not_chosen' end,
      v_request_id,'legal-proposal:'||v_row.id::text||':'||
        case when v_row.status='chosen' then 'chosen' else 'not-chosen' end,
      jsonb_build_object('request_id',v_request_id::text));
  end loop;
end;
$$;
revoke all on function public.choose_legal_proposal(uuid) from public,anon,authenticated;
grant execute on function public.choose_legal_proposal(uuid) to authenticated;

create or replace function public.submit_legal_review(
  p_request_id uuid,p_stars integer,p_comment text default null
) returns void language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid()); v_request public.legal_requests%rowtype;
  v_consultant uuid; v_comment text;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='pharmacy_owner') then raise exception 'wrong_role'; end if;
  if p_stars is null or p_stars not between 1 and 5 then raise exception 'invalid_stars'; end if;
  if p_comment is null then v_comment:='';
  else v_comment:=private.validate_legal_text(p_comment,0,800,'invalid_comment'); end if;
  select r.* into v_request from public.legal_requests r where r.id=p_request_id and r.owner_id=v_uid for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status<>'completed' then raise exception 'review_not_allowed'; end if;
  select p.consultant_id into v_consultant from public.legal_proposals p where p.id=v_request.matched_proposal_id;
  insert into public.legal_reviews(request_id,consultant_id,owner_id,stars,comment)
    values(p_request_id,v_consultant,v_uid,p_stars,v_comment);
  perform private.enqueue_notification(v_consultant,'legal_review_received',p_request_id,
    'legal-review:'||p_request_id::text||':received',jsonb_build_object('request_id',p_request_id::text));
exception when unique_violation then raise exception 'already_reviewed';
end;
$$;
revoke all on function public.submit_legal_review(uuid,integer,text)
  from public,anon,authenticated;
grant execute on function public.submit_legal_review(uuid,integer,text) to authenticated;

create or replace function private.expire_legal_requests(p_limit integer default 100)
returns integer language plpgsql security definer set search_path='' as $$
declare v_row record; v_count integer:=0; v_constants record;
begin
  select * into v_constants from private.legal_request_constants();
  for v_row in select r.id,r.owner_id,r.status from public.legal_requests r
    where (r.status='open' and r.expires_at<=now())
       or (r.status='draft' and r.created_at<=now()-v_constants.draft_window)
    order by coalesce(r.expires_at,r.created_at),r.id
    limit least(500,greatest(1,coalesce(p_limit,100)))
  loop
    perform 1 from public.profiles p where p.id=v_row.owner_id for update;
    perform 1 from public.legal_requests r where r.id=v_row.id for update;
    if v_row.status='open' and exists(select 1 from public.legal_requests r
      where r.id=v_row.id and r.status='open' and r.expires_at<=now()) then
      update public.legal_requests set status='expired' where id=v_row.id;
      update public.legal_proposals set status='rejected' where request_id=v_row.id and status='submitted';
      insert into public.legal_request_audit(request_id,actor_id,action)
        values(v_row.id,'00000000-0000-0000-0000-000000000000','expired');
      perform private.enqueue_notification(v_row.owner_id,'legal_request_expired',v_row.id,
        'legal-request:'||v_row.id::text||':expired',jsonb_build_object('request_id',v_row.id::text));
      v_count:=v_count+1;
    elsif v_row.status='draft' and exists(select 1 from public.legal_requests r
      where r.id=v_row.id and r.status='draft' and r.created_at<=now()-v_constants.draft_window) then
      update public.legal_requests set status='cancelled' where id=v_row.id;
      insert into public.legal_request_audit(request_id,actor_id,action)
        values(v_row.id,'00000000-0000-0000-0000-000000000000','draft_abandoned');
      v_count:=v_count+1;
    end if;
  end loop;
  return v_count;
end;
$$;
revoke all on function private.expire_legal_requests(integer)
  from public,anon,authenticated,service_role;
grant execute on function private.expire_legal_requests(integer) to service_role;

create or replace function private.notify_consultant_verification_decided()
returns trigger language plpgsql security definer set search_path='' as $$
declare v_user_id uuid;
begin
  if new.action not in ('approved','rejected','needs_resubmission') then return new; end if;
  select r.user_id into v_user_id from public.consultant_verification_requests r where r.id=new.request_id;
  if v_user_id is not null then
    perform private.enqueue_notification(v_user_id,'consultant_verification_decided',new.request_id,
      'consultant-verification-audit:'||new.id::text,jsonb_build_object('status',new.action));
  end if;
  return new;
end;
$$;
revoke all on function private.notify_consultant_verification_decided()
  from public,anon,authenticated,service_role;
