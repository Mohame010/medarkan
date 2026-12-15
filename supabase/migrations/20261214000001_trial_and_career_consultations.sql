-- Operational switches and editable allowances. Only trusted server code may
-- change these values; clients may read the switches for display purposes.
insert into public.app_config(key, value_ar, value_en) values
  ('trial_mode_enabled', 'false', 'false'),
  ('otp_whatsapp_enabled', 'true', 'true'),
  ('otp_email_enabled', 'true', 'true'),
  ('free_applications_per_window', '3', '3'),
  ('free_urgent_requests', '3', '3'),
  ('free_career_consultations', '1', '1')
on conflict (key) do nothing;

drop policy if exists app_config_public_gate_read on public.app_config;
create policy app_config_public_gate_read on public.app_config
  for select to anon using (key in (
    'force_update_enabled','force_update_store_url',
    'maintenance_enabled','maintenance_message','maintenance_expected_time',
    'otp_whatsapp_enabled','otp_email_enabled'
  ));

create or replace function private.trial_mode_enabled()
returns boolean language sql stable security definer set search_path = '' as $$
  select coalesce((select c.value_en = 'true' from public.app_config c
    where c.key = 'trial_mode_enabled'), false);
$$;
revoke all on function private.trial_mode_enabled() from public, anon, authenticated;
grant execute on function private.trial_mode_enabled() to authenticated;

create or replace function private.application_quota_constants()
returns table(free_limit integer, free_window interval,
  free_window_days integer, hard_limit integer, hard_window interval)
language sql stable security definer set search_path = '' as $$
  select case when private.trial_mode_enabled() then 2147483647 else
    coalesce((select c.value_en::integer from public.app_config c
      where c.key = 'free_applications_per_window'
      and c.value_en ~ '^[0-9]{1,7}$'), 3) end,
    interval '7 days', 7,
    case when private.trial_mode_enabled() then 2147483647 else 20 end,
    interval '24 hours';
$$;

create or replace function private.urgent_free_attempt_limit()
returns integer language sql stable security definer set search_path = '' as $$
  select case when private.trial_mode_enabled() then 2147483647 else
    coalesce((select c.value_en::integer from public.app_config c
      where c.key = 'free_urgent_requests'
      and c.value_en ~ '^[0-9]{1,7}$'), 3) end;
$$;

create or replace function private.urgent_constants()
returns table(baseline_price_piasters integer, max_owner_daily integer,
  max_responder_daily integer, live_window interval)
language sql stable security definer set search_path = '' as $$
  select 15000,
    case when private.trial_mode_enabled() then 2147483647 else 3 end,
    10, interval '24 hours';
$$;

alter table public.plans add column career_consultations_included integer
  not null default 0 check (career_consultations_included >= 0);
alter table public.subscriptions add column career_consultations_limit integer
  not null default 0 check (career_consultations_limit >= 0);
alter table public.subscriptions add column career_consultations_used integer
  not null default 0 check (career_consultations_used >= 0
    and career_consultations_used <= career_consultations_limit);

create function private.set_subscription_career_limit()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  select p.career_consultations_included into new.career_consultations_limit
  from public.plans p where p.id=new.plan_id;
  return new;
end; $$;
revoke all on function private.set_subscription_career_limit()
  from public,anon,authenticated;
create trigger set_subscription_career_limit before insert on public.subscriptions
  for each row execute function private.set_subscription_career_limit();

-- Existing plans can be resized in public.plans by a trusted administrator.
-- The free allowance is configured in app_config.
create function private.safe_career_text(p_text text,p_min integer,p_max integer)
returns boolean language sql immutable set search_path = '' as $$
  select p_text is not null and char_length(btrim(p_text)) between p_min and p_max
    and btrim(p_text) ~ '^[A-Za-z0-9ء-ي،؛.!?():/%+ -]+$';
$$;
revoke all on function private.safe_career_text(text,integer,integer)
  from public,anon,authenticated;

create table public.career_consultations (
  id uuid primary key default extensions.gen_random_uuid(),
  requester_id uuid not null references auth.users(id) on delete cascade,
  requester_role text not null check (requester_role in ('pharmacist','pharmacy_owner')),
  title text not null check (private.safe_career_text(title,3,100)),
  description text not null check (private.safe_career_text(description,10,2000)),
  status text not null default 'submitted'
    check (status in ('submitted','received','completed')),
  quota_source text not null check (quota_source in ('trial','free','subscription')),
  subscription_id uuid references public.subscriptions(id),
  response_message text check (response_message is null or
    private.safe_career_text(response_message,1,2000)),
  completion_method text check (completion_method in ('phone','message')),
  rating smallint check (rating between 1 and 5),
  review text check (review is null or private.safe_career_text(review,1,500)),
  received_at timestamptz,
  completed_at timestamptz,
  rated_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint career_rating_pair check ((rating is null) = (rated_at is null)),
  constraint career_subscription_pair check
    ((quota_source = 'subscription') = (subscription_id is not null))
);
create index career_consultations_requester_created
  on public.career_consultations(requester_id, created_at desc, id desc);
create index career_consultations_status_created
  on public.career_consultations(status, created_at desc, id desc);
create trigger set_career_consultations_updated_at before update
  on public.career_consultations for each row
  execute function private.set_updated_at();
alter table public.career_consultations enable row level security;
revoke all on public.career_consultations from public, anon, authenticated;
grant select on public.career_consultations to authenticated;
create policy career_consultations_select_own on public.career_consultations
  for select to authenticated using (requester_id = (select auth.uid()));

create table public.career_consultation_audit (
  id bigint generated always as identity primary key,
  consultation_id uuid not null references public.career_consultations(id) on delete cascade,
  actor_id uuid not null references auth.users(id),
  action text not null check (action in ('received','completed')),
  created_at timestamptz not null default now()
);
create index career_consultation_audit_consultation_created
  on public.career_consultation_audit(consultation_id,created_at);
alter table public.career_consultation_audit enable row level security;
revoke all on public.career_consultation_audit from public,anon,authenticated;
revoke all on sequence public.career_consultation_audit_id_seq
  from public,anon,authenticated;

create function private.request_career_consultation(
  p_role text, p_title text, p_description text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid()); v_sub public.subscriptions%rowtype;
  v_count integer; v_limit integer; v_source text; v_id uuid;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if p_role not in ('pharmacist','pharmacy_owner') or not exists (
    select 1 from public.user_roles r where r.user_id=v_uid and r.role=p_role
  ) then raise exception 'wrong_role'; end if;
  if not private.safe_career_text(p_title,3,100)
    or not private.safe_career_text(p_description,10,2000)
  then raise exception 'invalid_text'; end if;
  perform 1 from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if private.trial_mode_enabled() then
    v_source := 'trial';
  else
    select coalesce(c.value_en::integer, 1) into v_limit
    from public.app_config c where c.key='free_career_consultations'
      and c.value_en ~ '^[0-9]{1,7}$';
    v_limit := coalesce(v_limit,1);
    select count(*) into v_count from public.career_consultations c
      where c.requester_id=v_uid and c.quota_source='free';
    if v_count < v_limit then
      v_source := 'free';
    else
      select s.* into v_sub from public.subscriptions s
      join public.plans p on p.id=s.plan_id
      where s.user_id=v_uid and s.status='active'
        and s.starts_at<=now() and now()<s.ends_at
        and s.career_consultations_used<s.career_consultations_limit
        and p.audience=case when p_role='pharmacist' then 'practitioner' else 'owner' end
      order by s.ends_at,s.id limit 1 for update of s;
      if not found then raise exception 'quota_exhausted'; end if;
      update public.subscriptions s set
        career_consultations_used=career_consultations_used+1 where s.id=v_sub.id;
      v_source := 'subscription';
    end if;
  end if;
  insert into public.career_consultations(requester_id,requester_role,title,
    description,quota_source,subscription_id)
  values(v_uid,p_role,btrim(p_title),btrim(p_description),v_source,
    case when v_source='subscription' then v_sub.id else null end)
  returning id into v_id;
  return v_id;
end; $$;
revoke all on function private.request_career_consultation(text,text,text)
  from public, anon, authenticated;
grant execute on function private.request_career_consultation(text,text,text)
  to authenticated;
create function public.request_career_consultation(
  p_role text,p_title text,p_description text) returns uuid
language sql security invoker set search_path = '' as $$
  select private.request_career_consultation(p_role,p_title,p_description);
$$;
revoke all on function public.request_career_consultation(text,text,text)
  from public,anon,authenticated;
grant execute on function public.request_career_consultation(text,text,text)
  to authenticated;

create function private.admin_list_career_consultations(p_limit integer default 20)
returns table(id uuid,requester_role text,title text,description text,
  status text,full_name text,phone text,created_at timestamptz)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not exists(select 1 from public.admin_users a
    where a.user_id=(select auth.uid()))
    or coalesce((select auth.jwt()->>'aal'),'') <> 'aal2'
  then raise exception 'forbidden'; end if;
  return query select c.id,c.requester_role,c.title,c.description,c.status,
    p.full_name,u.phone,c.created_at
  from public.career_consultations c
  join public.profiles p on p.id=c.requester_id
  join auth.users u on u.id=c.requester_id
  order by c.created_at desc,c.id desc limit least(greatest(p_limit,1),50);
end; $$;
revoke all on function private.admin_list_career_consultations(integer)
  from public,anon,authenticated;
grant execute on function private.admin_list_career_consultations(integer)
  to authenticated;
create function public.admin_list_career_consultations(p_limit integer default 20)
returns table(id uuid,requester_role text,title text,description text,
  status text,full_name text,phone text,created_at timestamptz)
language sql security invoker set search_path = '' as $$
  select * from private.admin_list_career_consultations(p_limit);
$$;
revoke all on function public.admin_list_career_consultations(integer)
  from public,anon,authenticated;
grant execute on function public.admin_list_career_consultations(integer)
  to authenticated;

create function private.admin_update_career_consultation(
  p_id uuid,p_status text,p_message text default null,
  p_completion_method text default null) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not exists(select 1 from public.admin_users a
    where a.user_id=(select auth.uid()))
    or coalesce((select auth.jwt()->>'aal'),'') <> 'aal2'
  then raise exception 'forbidden'; end if;
  if p_status not in ('received','completed') or
    (p_message is not null and not private.safe_career_text(p_message,1,2000)) or
    (p_status='completed' and
      (p_completion_method is null or p_completion_method not in ('phone','message')))
  then raise exception 'invalid_input'; end if;
  update public.career_consultations c set status=p_status,
    response_message=coalesce(btrim(p_message),c.response_message),
    completion_method=case when p_status='completed' then p_completion_method else null end,
    received_at=coalesce(c.received_at,now()),
    completed_at=case when p_status='completed' then now() else null end
  where c.id=p_id and c.status<>'completed';
  if not found then raise exception 'consultation_not_found'; end if;
  insert into public.career_consultation_audit(consultation_id,actor_id,action)
    values(p_id,(select auth.uid()),p_status);
  if p_status='completed' then
    insert into public.notifications(user_id,event_type,entity_id,event_key,data)
    select c.requester_id,'career_consultation_completed',c.id,
      'career_consultation_completed:'||c.id::text,
      '{}'::jsonb
    from public.career_consultations c where c.id=p_id
    on conflict(event_key) do nothing;
  end if;
end; $$;
revoke all on function private.admin_update_career_consultation(uuid,text,text,text)
  from public,anon,authenticated;
grant execute on function private.admin_update_career_consultation(uuid,text,text,text)
  to authenticated;
create function public.admin_update_career_consultation(
  p_id uuid,p_status text,p_message text default null,
  p_completion_method text default null) returns void
language sql security invoker set search_path = '' as $$
  select private.admin_update_career_consultation(p_id,p_status,p_message,p_completion_method);
$$;
revoke all on function public.admin_update_career_consultation(uuid,text,text,text)
  from public,anon,authenticated;
grant execute on function public.admin_update_career_consultation(uuid,text,text,text)
  to authenticated;

create function private.rate_career_consultation(
  p_id uuid,p_rating smallint,p_review text default null) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if p_rating not between 1 and 5 or
    (p_review is not null and btrim(p_review)<>'' and
      not private.safe_career_text(p_review,1,500))
  then raise exception 'invalid_review'; end if;
  update public.career_consultations c
  set rating=p_rating,review=nullif(btrim(p_review),''),rated_at=now()
  where c.id=p_id and c.requester_id=(select auth.uid())
    and c.status='completed' and c.rating is null;
  if not found then raise exception 'consultation_not_found'; end if;
end; $$;
revoke all on function private.rate_career_consultation(uuid,smallint,text)
  from public,anon,authenticated;
grant execute on function private.rate_career_consultation(uuid,smallint,text)
  to authenticated;
create function public.rate_career_consultation(
  p_id uuid,p_rating smallint,p_review text default null) returns void
language sql security invoker set search_path = '' as $$
  select private.rate_career_consultation(p_id,p_rating,p_review);
$$;
revoke all on function public.rate_career_consultation(uuid,smallint,text)
  from public,anon,authenticated;
grant execute on function public.rate_career_consultation(uuid,smallint,text)
  to authenticated;

alter table public.notifications drop constraint notifications_event_type_check;
alter table public.notifications add constraint notifications_event_type_check
  check (event_type in (
    'new_application','application_status_changed',
    'practitioner_verification_decided','pharmacy_verification_decided',
    'consultant_verification_decided','urgent_request_new','urgent_payment_confirmed',
    'urgent_response_received','urgent_response_chosen','urgent_response_not_chosen',
    'urgent_request_cancelled','urgent_request_expired',
    'legal_request_new','legal_direct_inquiry','legal_proposal_received',
    'legal_proposal_chosen','legal_proposal_not_chosen','legal_request_cancelled',
    'legal_request_expired','legal_review_received',
    'career_consultation_completed'
  ));
