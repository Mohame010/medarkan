-- Step 13b: urgent events on the existing notification inbox and outbox.

alter table public.notification_preferences
  add column urgent_requests_push boolean not null default true;

alter table public.notifications drop constraint notifications_event_type_check;
alter table public.notifications add constraint notifications_event_type_check
  check (event_type in (
    'new_application','application_status_changed',
    'practitioner_verification_decided','pharmacy_verification_decided',
    'urgent_request_new','urgent_payment_confirmed','urgent_response_received',
    'urgent_response_chosen','urgent_response_not_chosen',
    'urgent_request_cancelled','urgent_request_expired'
  ));

create table public.urgent_notification_daily_usage (
  user_id uuid not null references auth.users(id) on delete cascade,
  usage_date date not null,
  push_count integer not null default 0 check (push_count between 0 and 3),
  updated_at timestamptz not null default now(),
  primary key (user_id,usage_date)
);
create index idx_urgent_notification_daily_usage_date
  on public.urgent_notification_daily_usage (usage_date,user_id);
alter table public.urgent_notification_daily_usage enable row level security;
revoke all on public.urgent_notification_daily_usage
  from public,anon,authenticated,service_role;

drop function public.get_my_notification_preferences();
drop function private.get_my_notification_preferences();
create function private.get_my_notification_preferences()
returns table (
  push_enabled boolean,new_application_push boolean,
  application_status_push boolean,verification_push boolean,
  urgent_requests_push boolean
) language plpgsql stable security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid());
begin
 if v_uid is null then raise exception 'unauthorized'; end if;
 return query select coalesce(p.push_enabled,true),coalesce(p.new_application_push,true),
   coalesce(p.application_status_push,true),coalesce(p.verification_push,true),
   coalesce(p.urgent_requests_push,true)
 from (values(v_uid)) caller(user_id) left join public.notification_preferences p on p.user_id=caller.user_id;
end; $$;
revoke all on function private.get_my_notification_preferences() from public,anon;
grant execute on function private.get_my_notification_preferences() to authenticated;
create function public.get_my_notification_preferences()
returns table (push_enabled boolean,new_application_push boolean,
application_status_push boolean,verification_push boolean,urgent_requests_push boolean)
language sql stable set search_path='' as $$ select * from private.get_my_notification_preferences(); $$;
revoke all on function public.get_my_notification_preferences() from public,anon;
grant execute on function public.get_my_notification_preferences() to authenticated;

drop function public.update_my_notification_preferences(boolean,boolean,boolean,boolean);
drop function private.update_my_notification_preferences(boolean,boolean,boolean,boolean);
create function private.update_my_notification_preferences(
  p_push_enabled boolean,p_new_application_push boolean,
  p_application_status_push boolean,p_verification_push boolean,
  p_urgent_requests_push boolean
) returns void language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=(select auth.uid());
begin
 if v_uid is null then raise exception 'unauthorized'; end if;
 if p_push_enabled is null or p_new_application_push is null or
   p_application_status_push is null or p_verification_push is null or
   p_urgent_requests_push is null then raise exception 'invalid_preferences'; end if;
 insert into public.notification_preferences(user_id,push_enabled,new_application_push,
   application_status_push,verification_push,urgent_requests_push)
 values(v_uid,p_push_enabled,p_new_application_push,p_application_status_push,
   p_verification_push,p_urgent_requests_push)
 on conflict(user_id) do update set push_enabled=excluded.push_enabled,
   new_application_push=excluded.new_application_push,
   application_status_push=excluded.application_status_push,
   verification_push=excluded.verification_push,
   urgent_requests_push=excluded.urgent_requests_push;
end; $$;
revoke all on function private.update_my_notification_preferences(boolean,boolean,boolean,boolean,boolean) from public,anon;
grant execute on function private.update_my_notification_preferences(boolean,boolean,boolean,boolean,boolean) to authenticated;
create function public.update_my_notification_preferences(
  p_push_enabled boolean,p_new_application_push boolean,
  p_application_status_push boolean,p_verification_push boolean,
  p_urgent_requests_push boolean
) returns void language sql set search_path='' as $$
 select private.update_my_notification_preferences(p_push_enabled,p_new_application_push,
   p_application_status_push,p_verification_push,p_urgent_requests_push);
$$;
revoke all on function public.update_my_notification_preferences(boolean,boolean,boolean,boolean,boolean) from public,anon;
grant execute on function public.update_my_notification_preferences(boolean,boolean,boolean,boolean,boolean) to authenticated;

create or replace function private.enqueue_notification(
  p_user_id uuid,p_event_type text,p_entity_id uuid,p_event_key text,p_data jsonb
) returns uuid language plpgsql security definer set search_path='' as $$
declare v_notification_id uuid; v_push_allowed boolean; v_usage integer;
v_token_id uuid; v_date date:=(now() at time zone 'Africa/Cairo')::date;
begin
 insert into public.notifications(user_id,event_type,entity_id,event_key,data)
 values(p_user_id,p_event_type,p_entity_id,p_event_key,coalesce(p_data,'{}'::jsonb))
 on conflict(event_key) do nothing returning id into v_notification_id;
 if v_notification_id is null then return null; end if;

 select coalesce(p.push_enabled,true) and case
   when p_event_type='new_application' then coalesce(p.new_application_push,true)
   when p_event_type='application_status_changed' then coalesce(p.application_status_push,true)
   when p_event_type like 'urgent_%' then coalesce(p.urgent_requests_push,true)
   else coalesce(p.verification_push,true) end
 into v_push_allowed from (values(p_user_id)) recipient(user_id)
 left join public.notification_preferences p on p.user_id=recipient.user_id;

 if p_event_type='urgent_response_not_chosen' then v_push_allowed:=false; end if;
 if p_event_type='urgent_response_received' and exists(
   select 1 from public.notifications n where n.user_id=p_user_id
   and n.event_type='urgent_response_received' and n.entity_id=p_entity_id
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
 end if;

 for v_token_id in select t.id from public.device_tokens t where t.user_id=p_user_id for key share loop
   insert into public.notification_deliveries(notification_id,device_token_id,user_id)
   values(v_notification_id,v_token_id,p_user_id)
   on conflict(notification_id,device_token_id) do nothing;
 end loop;
 update public.notifications n set push_enqueued=true where n.id=v_notification_id
 and exists(select 1 from public.notification_deliveries d where d.notification_id=v_notification_id);
 return v_notification_id;
end; $$;
revoke all on function private.enqueue_notification(uuid,text,uuid,text,jsonb)
  from public,anon,authenticated,service_role;

create function private.notify_urgent_request_status()
returns trigger language plpgsql security definer set search_path='' as $$
declare v_recipient uuid;
begin
 if new.status='live' and old.status='awaiting_payment' then
   for v_recipient in
     select vc.user_id from public.verified_credentials vc
     join public.profiles p on p.id=vc.user_id
     join public.user_roles r on r.user_id=vc.user_id and r.role='pharmacist'
      left join public.notification_preferences np on np.user_id=vc.user_id
     where vc.kind='pharmacist' and vc.expires_on>=(now() at time zone 'Africa/Cairo')::date
       and p.governorate_id=new.governorate_id and vc.user_id<>new.owner_id
        and coalesce(np.push_enabled,true)
        and coalesce(np.urgent_requests_push,true)
     order by (select max(n.created_at) from public.notifications n
       where n.user_id=vc.user_id and n.event_type='urgent_request_new') nulls first,vc.user_id
     limit 100
   loop
     perform private.enqueue_notification(v_recipient,'urgent_request_new',new.id,
       'urgent:'||new.id::text||':new:'||v_recipient::text,
       jsonb_build_object('request_id',new.id::text));
   end loop;
   if new.payment_status='paid' then
     perform private.enqueue_notification(new.owner_id,'urgent_payment_confirmed',new.id,
       'urgent:'||new.id::text||':payment-confirmed',jsonb_build_object('request_id',new.id::text));
   end if;
 elsif new.status='cancelled' and old.status='matched' then
   select r.responder_id into v_recipient from public.urgent_responses r where r.id=old.matched_response_id;
   if v_recipient is not null then perform private.enqueue_notification(v_recipient,'urgent_request_cancelled',new.id,
     'urgent:'||new.id::text||':cancelled',jsonb_build_object('request_id',new.id::text)); end if;
 elsif new.status='expired' and old.status='live' then
   perform private.enqueue_notification(new.owner_id,'urgent_request_expired',new.id,
     'urgent:'||new.id::text||':expired',jsonb_build_object('request_id',new.id::text));
 end if;
 return new;
end; $$;
revoke all on function private.notify_urgent_request_status() from public,anon,authenticated,service_role;
create trigger notify_urgent_request_status after update of status on public.urgent_requests
for each row execute function private.notify_urgent_request_status();

create function private.notify_urgent_response_change()
returns trigger language plpgsql security definer set search_path='' as $$
declare v_owner uuid;
begin
 select u.owner_id into v_owner from public.urgent_requests u where u.id=new.request_id;
 if tg_op='INSERT' then
   perform private.enqueue_notification(v_owner,'urgent_response_received',new.request_id,
     'urgent-response:'||new.id::text||':received',jsonb_build_object('request_id',new.request_id::text));
 elsif new.status is distinct from old.status and new.status='chosen' then
   perform private.enqueue_notification(new.responder_id,'urgent_response_chosen',new.request_id,
     'urgent-response:'||new.id::text||':chosen',jsonb_build_object('request_id',new.request_id::text));
 elsif new.status is distinct from old.status and new.status='rejected' and old.status='submitted' then
   perform private.enqueue_notification(new.responder_id,'urgent_response_not_chosen',new.request_id,
     'urgent-response:'||new.id::text||':not-chosen',jsonb_build_object('request_id',new.request_id::text));
 end if;
 return new;
end; $$;
revoke all on function private.notify_urgent_response_change() from public,anon,authenticated,service_role;
create trigger notify_urgent_response_change after insert or update of status on public.urgent_responses
for each row execute function private.notify_urgent_response_change();

create function private.cleanup_urgent_notification_usage(p_limit integer default 100)
returns integer language plpgsql security definer set search_path='' as $$
declare v_limit integer:=least(greatest(coalesce(p_limit,100),1),500); v_deleted integer;
begin
 with candidates as (
   select u.user_id,u.usage_date from public.urgent_notification_daily_usage u
   where u.usage_date<(now() at time zone 'Africa/Cairo')::date-45
   order by u.usage_date,u.user_id for update skip locked limit v_limit
 )
 delete from public.urgent_notification_daily_usage u using candidates c
 where u.user_id=c.user_id and u.usage_date=c.usage_date;
 get diagnostics v_deleted=row_count;
 return v_deleted;
end; $$;
revoke all on function private.cleanup_urgent_notification_usage(integer)
  from public,anon,authenticated;
grant execute on function private.cleanup_urgent_notification_usage(integer) to service_role;

create function public.cleanup_urgent_notification_usage(p_limit integer default 100)
returns integer language sql set search_path='' as $$
 select private.cleanup_urgent_notification_usage(p_limit);
$$;
revoke all on function public.cleanup_urgent_notification_usage(integer)
  from public,anon,authenticated;
grant execute on function public.cleanup_urgent_notification_usage(integer) to service_role;

comment on trigger notify_urgent_request_status on public.urgent_requests is
  'Runs only on the single make_urgent_request_live transition and later terminal status changes; uses the existing outbox.';
