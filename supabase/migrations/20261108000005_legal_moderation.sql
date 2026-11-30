-- Step 14h Stage 1: legal consultation moderation.
-- This migration uses the existing verification-admin gate and keeps a
-- separate polymorphic audit because legal targets are not verification rows.

create table public.legal_content_reports (
  id uuid primary key default extensions.gen_random_uuid(),
  reporter_id uuid not null references auth.users(id) on delete cascade,
  target_type text not null check (target_type in ('review','request','consultant')),
  target_id uuid not null,
  reason_code text not null check (reason_code in (
    'spam','misleading','contact_outside_app','fake_or_fraud',
    'inappropriate_content','defamatory','other')),
  status text not null default 'open' check (status in ('open','resolved')),
  resolution_action text check (resolution_action in (
    'dismiss','hide_review','close_request','suspend_consultant')),
  resolved_by uuid references auth.users(id) on delete set null,
  resolved_at timestamptz,
  created_at timestamptz not null default now(),
  constraint legal_report_resolution_check check (
    (status='open' and resolution_action is null and resolved_by is null and resolved_at is null)
    or (status='resolved' and resolution_action is not null and resolved_by is not null and resolved_at is not null)
  )
);
create index idx_legal_reports_queue on public.legal_content_reports(created_at desc,id desc) where status='open';
create unique index uq_legal_reports_reporter_target_open
  on public.legal_content_reports(reporter_id,target_type,target_id) where status='open';
alter table public.legal_content_reports enable row level security;
revoke all on public.legal_content_reports from public,anon,authenticated,service_role;

create table public.legal_moderation_audit (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users(id) on delete set null,
  target_type text not null check (target_type in ('review','request','consultant')),
  target_id uuid not null,
  action text not null check (action in ('report_created','dismiss','hide_review','close_request','suspend_consultant','set_consultant_suspension')),
  data jsonb not null default '{}'::jsonb check (jsonb_typeof(data)='object'),
  created_at timestamptz not null default now()
);
create index idx_legal_moderation_audit_target on public.legal_moderation_audit(target_type,target_id,created_at desc,id desc);
alter table public.legal_moderation_audit enable row level security;
revoke all on public.legal_moderation_audit from public,anon,authenticated,service_role;
create function private.prevent_legal_moderation_audit_change()
returns trigger language plpgsql set search_path='' as $$
begin
  if tg_op in ('UPDATE','DELETE') then raise exception 'audit_immutable'; end if;
  return new;
end;
$$;
revoke all on function private.prevent_legal_moderation_audit_change() from public,anon,authenticated,service_role;
create trigger legal_moderation_audit_append_only
before update or delete on public.legal_moderation_audit
for each row execute function private.prevent_legal_moderation_audit_change();

create or replace function public.report_legal_content(
  p_target_type text,p_target_id uuid,p_reason_code text
) returns uuid language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=auth.uid(); v_id uuid;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if p_target_type is null or p_target_type not in ('review','request','consultant') then raise exception 'invalid_target'; end if;
  if p_target_id is null then raise exception 'target_not_found'; end if;
  if p_reason_code is null or p_reason_code not in ('spam','misleading','contact_outside_app','fake_or_fraud','inappropriate_content','defamatory','other') then raise exception 'invalid_reason'; end if;
  if p_target_type='review' and not exists (
    select 1 from public.legal_reviews rv
    join public.legal_requests lr on lr.id=rv.request_id
    join public.user_roles ur on ur.user_id=v_uid
    where rv.request_id=p_target_id and (rv.owner_id=v_uid or rv.consultant_id=v_uid
      or (ur.role='pharmacy_owner' and rv.status='visible'))
  ) then raise exception 'target_not_found'; end if;
  if p_target_type='request' and not exists (
    select 1 from public.legal_requests lr
    where lr.id=p_target_id and (
      lr.owner_id=v_uid or
      (exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='legal_consultant')
        and lr.status='open' and (lr.target_consultant_id is null or lr.target_consultant_id=v_uid))
    )
  ) then raise exception 'target_not_found'; end if;
  if p_target_type='consultant' and not exists (
    select 1 from public.consultant_profiles cp
    where cp.user_id=p_target_id and (
      cp.user_id=v_uid or
      (exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='pharmacy_owner')
       and cp.is_listed and not cp.is_suspended and private.has_current_consultant_credential(cp.user_id))
    )
  ) then raise exception 'target_not_found'; end if;
  if (select count(*) from public.legal_content_reports r where r.reporter_id=v_uid and r.created_at>now()-interval '24 hours')>=10 then raise exception 'report_limit_reached'; end if;
  insert into public.legal_content_reports(reporter_id,target_type,target_id,reason_code)
    values(v_uid,p_target_type,p_target_id,p_reason_code) returning id into v_id;
  insert into public.legal_moderation_audit(actor_id,target_type,target_id,action,data)
    values(v_uid,p_target_type,p_target_id,'report_created',jsonb_build_object('report_id',v_id,'reason_code',p_reason_code));
  return v_id;
exception when unique_violation then raise exception 'already_reported';
end;
$$;
revoke all on function public.report_legal_content(text,uuid,text) from public,anon;
grant execute on function public.report_legal_content(text,uuid,text) to authenticated;

create or replace function public.admin_list_legal_reports(
  p_limit integer default 20,p_after_created_at timestamptz default null,p_after_id uuid default null
) returns table(report_id uuid,reporter_id uuid,target_type text,target_id uuid,reason_code text,status text,created_at timestamptz)
language plpgsql security definer set search_path='' as $$
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  if p_limit is null or p_limit not between 1 and 100 or (p_after_created_at is null)<>(p_after_id is null) then raise exception 'invalid_filter'; end if;
  return query select r.id,r.reporter_id,r.target_type,r.target_id,r.reason_code,r.status,r.created_at
  from public.legal_content_reports r where r.status='open'
    and (p_after_created_at is null or (r.created_at,r.id)<(p_after_created_at,p_after_id))
  order by r.created_at desc,r.id desc limit p_limit;
end;
$$;
revoke all on function public.admin_list_legal_reports(integer,timestamptz,uuid) from public,anon,authenticated;
grant execute on function public.admin_list_legal_reports(integer,timestamptz,uuid) to authenticated;

create or replace function public.admin_resolve_legal_report(
  p_report_id uuid,p_action text
) returns void language plpgsql security definer set search_path='' as $$
declare v_admin uuid:=auth.uid(); v_report public.legal_content_reports%rowtype; v_now timestamptz:=now();
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  if p_action is null or p_action not in ('dismiss','hide_review','close_request','suspend_consultant') then raise exception 'invalid_action'; end if;
  select * into v_report from public.legal_content_reports r where r.id=p_report_id and r.status='open' for update;
  if not found then raise exception 'report_not_found'; end if;
  if p_action='hide_review' and v_report.target_type<>'review' then raise exception 'invalid_action'; end if;
  if p_action='close_request' and v_report.target_type<>'request' then raise exception 'invalid_action'; end if;
  if p_action='suspend_consultant' and v_report.target_type<>'consultant' then raise exception 'invalid_action'; end if;
  if p_action='hide_review' then update public.legal_reviews set status='hidden' where request_id=v_report.target_id; end if;
  if p_action='close_request' then update public.legal_requests set status='cancelled' where id=v_report.target_id and status not in ('completed','cancelled','expired'); end if;
  if p_action='suspend_consultant' then update public.consultant_profiles set is_suspended=true where user_id=v_report.target_id; end if;
  update public.legal_content_reports set status='resolved',resolution_action=p_action,resolved_by=v_admin,resolved_at=v_now
    where target_type=v_report.target_type and target_id=v_report.target_id and status='open';
  insert into public.legal_moderation_audit(actor_id,target_type,target_id,action,data)
    values(v_admin,v_report.target_type,v_report.target_id,p_action,jsonb_build_object('report_id',p_report_id,'resolved_count',(select count(*) from public.legal_content_reports where target_type=v_report.target_type and target_id=v_report.target_id and resolved_at=v_now)));
end;
$$;
revoke all on function public.admin_resolve_legal_report(uuid,text) from public,anon,authenticated;
grant execute on function public.admin_resolve_legal_report(uuid,text) to authenticated;

create or replace function public.admin_set_consultant_suspension(
  p_consultant_id uuid,p_suspended boolean
) returns void language plpgsql security definer set search_path='' as $$
declare v_admin uuid:=auth.uid();
begin
  if not private.is_verification_admin() then raise exception 'forbidden'; end if;
  if p_consultant_id is null or not exists(select 1 from public.user_roles ur where ur.user_id=p_consultant_id and ur.role='legal_consultant') then raise exception 'consultant_not_found'; end if;
  update public.consultant_profiles set is_suspended=coalesce(p_suspended,false) where user_id=p_consultant_id;
  insert into public.legal_moderation_audit(actor_id,target_type,target_id,action,data)
    values(v_admin,'consultant',p_consultant_id,'set_consultant_suspension',jsonb_build_object('suspended',coalesce(p_suspended,false)));
end;
$$;
revoke all on function public.admin_set_consultant_suspension(uuid,boolean) from public,anon,authenticated;
grant execute on function public.admin_set_consultant_suspension(uuid,boolean) to authenticated;
