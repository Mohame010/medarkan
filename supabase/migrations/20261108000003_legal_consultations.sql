-- Step 14c: legal consultation requests, proposals, directory, and reviews.
-- Mutation lock order is profile, request, subscription, proposal/review.

create function private.legal_request_constants()
returns table (
  open_window interval, draft_window interval, file_retention interval,
  owner_daily_limit integer, owner_open_limit integer,
  direct_daily_limit integer, public_proposal_limit integer
) language sql immutable security definer set search_path = '' as $$
  select interval '7 days', interval '2 hours', interval '30 days', 5, 3, 5, 15;
$$;
comment on function private.legal_request_constants() is
  'Step 14c limits. The 30-day attachment retention is a placeholder pending legal review.';
revoke all on function private.legal_request_constants()
  from public,anon,authenticated,service_role;

create table public.legal_requests (
  id uuid primary key default extensions.gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  pharmacy_id uuid references public.pharmacies(id) on delete set null,
  target_consultant_id uuid references public.consultant_profiles(user_id) on delete cascade,
  category text not null references public.legal_specialties(code),
  urgency text not null check (urgency in ('normal','urgent')),
  title text not null check (char_length(title) between 5 and 100),
  description text not null check (char_length(description) between 20 and 2000),
  governorate_id smallint not null references public.governorates(id),
  status text not null default 'draft' check (
    status in ('draft','open','matched','completed','cancelled','expired')
  ),
  upload_batch_id uuid not null default extensions.gen_random_uuid(),
  attachment_count smallint not null default 0 check (attachment_count between 0 and 8),
  owner_contact_phone text not null,
  expires_at timestamptz,
  published_at timestamptz,
  matched_proposal_id uuid,
  matched_at timestamptz,
  completed_at timestamptz,
  files_deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint legal_requests_text_controls_check check (
    title !~ E'[\u0000-\u001F\u007F-\u009F]'
    and description !~ E'[\u0000-\u001F\u007F-\u009F]'
  )
);
create index idx_legal_requests_owner_keyset
  on public.legal_requests(owner_id,created_at desc,id desc);
create index idx_legal_requests_public_keyset
  on public.legal_requests(category,governorate_id,urgency,published_at desc,id desc)
  where status = 'open' and target_consultant_id is null;
create index idx_legal_requests_target_keyset
  on public.legal_requests(target_consultant_id,published_at desc,id desc)
  where status = 'open' and target_consultant_id is not null;
create index idx_legal_requests_expiry on public.legal_requests(expires_at,id)
  where status = 'open';
create trigger set_legal_requests_updated_at before update on public.legal_requests
  for each row execute function private.set_updated_at();
alter table public.legal_requests enable row level security;
revoke all on public.legal_requests from public,anon,authenticated;

create table public.legal_proposals (
  id uuid primary key default extensions.gen_random_uuid(),
  request_id uuid not null references public.legal_requests(id) on delete cascade,
  consultant_id uuid not null references auth.users(id) on delete cascade,
  message text not null check (char_length(message) between 1 and 500),
  rate_snapshot_piasters integer not null check (rate_snapshot_piasters between 10000 and 1000000),
  consultant_snapshot jsonb not null check (jsonb_typeof(consultant_snapshot) = 'object'),
  consultant_contact_phone text,
  consented_at timestamptz,
  quota_source text not null check (quota_source in ('free','subscription','direct')),
  subscription_id uuid references public.subscriptions(id) on delete set null,
  status text not null default 'submitted' check (
    status in ('submitted','withdrawn','chosen','rejected','declined')
  ),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint uq_legal_proposals_request_consultant unique(request_id,consultant_id),
  constraint legal_proposals_contact_consent_check check (
    status = 'declined' or (consultant_contact_phone is not null and consented_at is not null)
  )
);
create index idx_legal_proposals_request_keyset
  on public.legal_proposals(request_id,created_at desc,id desc);
create index idx_legal_proposals_consultant_keyset
  on public.legal_proposals(consultant_id,created_at desc,id desc);
create index idx_legal_proposals_free_quota
  on public.legal_proposals(consultant_id,created_at desc)
  where quota_source = 'free';
create trigger set_legal_proposals_updated_at before update on public.legal_proposals
  for each row execute function private.set_updated_at();
alter table public.legal_proposals enable row level security;
revoke all on public.legal_proposals from public,anon,authenticated;

alter table public.legal_requests add constraint legal_requests_matched_proposal_fk
  foreign key(matched_proposal_id) references public.legal_proposals(id) on delete cascade;

create table public.legal_reviews (
  request_id uuid primary key references public.legal_requests(id) on delete cascade,
  consultant_id uuid not null references auth.users(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  stars smallint not null check (stars between 1 and 5),
  comment text not null default '' check (char_length(comment) between 0 and 800),
  status text not null default 'visible' check (status in ('visible','hidden')),
  created_at timestamptz not null default now(),
  constraint legal_reviews_comment_controls_check check (
    comment !~ E'[\u0000-\u001F\u007F-\u009F]'
  )
);
create index idx_legal_reviews_consultant_keyset
  on public.legal_reviews(consultant_id,created_at desc,request_id desc);
alter table public.legal_reviews enable row level security;
revoke all on public.legal_reviews from public,anon,authenticated;

create table public.legal_request_audit (
  id bigint generated always as identity primary key,
  request_id uuid not null references public.legal_requests(id) on delete cascade,
  actor_id uuid,
  action text not null check (action in (
    'created','published','cancelled','matched','completed','expired','draft_abandoned','files_purged'
  )),
  data jsonb not null default '{}'::jsonb check (jsonb_typeof(data) = 'object'),
  created_at timestamptz not null default now()
);
create index idx_legal_request_audit_request_created
  on public.legal_request_audit(request_id,created_at desc,id desc);
alter table public.legal_request_audit enable row level security;
revoke all on public.legal_request_audit from public,anon,authenticated,service_role;
revoke all on sequence public.legal_request_audit_id_seq
  from public,anon,authenticated,service_role;
create function private.prevent_legal_request_audit_change()
returns trigger language plpgsql set search_path = '' as $$
begin
  if current_user<>(select pg_catalog.pg_get_userbyid(c.relowner)
    from pg_catalog.pg_class c where c.oid='public.legal_request_audit'::pg_catalog.regclass) then
    raise exception 'audit_immutable';
  end if;
  return case when tg_op='DELETE' then old else new end;
end;
$$;
revoke all on function private.prevent_legal_request_audit_change()
  from public,anon,authenticated,service_role;
create trigger legal_request_audit_append_only before update or delete on public.legal_request_audit
  for each row execute function private.prevent_legal_request_audit_change();

create function private.refresh_consultant_legal_rating()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_consultant_id uuid := coalesce(new.consultant_id,old.consultant_id);
begin
  update public.consultant_profiles as cp set
    rating_avg = coalesce((select round(avg(r.stars)::numeric,2)
      from public.legal_reviews as r
      where r.consultant_id=v_consultant_id and r.status='visible'),0),
    rating_count = (select count(*)::integer from public.legal_reviews as r
      where r.consultant_id=v_consultant_id and r.status='visible')
  where cp.user_id=v_consultant_id;
  if tg_op='DELETE' then return old; end if;
  return new;
end;
$$;
revoke all on function private.refresh_consultant_legal_rating()
  from public,anon,authenticated,service_role;
create trigger refresh_consultant_legal_rating
  after insert or update of stars,status or delete on public.legal_reviews
  for each row execute function private.refresh_consultant_legal_rating();

create function private.legal_consultant_snapshot(p_user_id uuid)
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'full_name',p.full_name,
    'years_since_first_registration',greatest(0,
      extract(year from (now() at time zone 'Africa/Cairo'))::integer-
      cp.bar_first_registration_year),
    'rating_avg',cp.rating_avg,'rating_count',cp.rating_count,
    'specialties',coalesce((select jsonb_agg(cs.specialty_code order by ls.sort_order,cs.specialty_code)
      from public.consultant_specialties cs
      join public.legal_specialties ls on ls.code=cs.specialty_code
      where cs.user_id=p_user_id),'[]'::jsonb)
  )
  from public.profiles p join public.consultant_profiles cp on cp.user_id=p.id
  where p.id=p_user_id;
$$;
revoke all on function private.legal_consultant_snapshot(uuid)
  from public,anon,authenticated,service_role;

create function private.validate_legal_text(
  p_value text,p_min integer,p_max integer,p_error text
) returns text language plpgsql immutable set search_path = '' as $$
declare v_value text;
begin
  if p_value is null or p_value ~ E'[\u0000-\u001F\u007F-\u009F]' then
    raise exception '%',p_error;
  end if;
  v_value:=private.clean_text(p_value);
  if char_length(v_value) not between p_min and p_max then raise exception '%',p_error; end if;
  if private.job_contains_contact_info(v_value) then raise exception 'contact_info_not_allowed'; end if;
  return v_value;
end;
$$;
revoke all on function private.validate_legal_text(text,integer,integer,text)
  from public,anon,authenticated,service_role;

create function private.legal_phone(p_user_id uuid,p_fallback text)
returns text language plpgsql stable security definer set search_path = '' as $$
declare v_auth_phone text; v_phone text;
begin
  select nullif(pg_catalog.btrim(u.phone),'') into v_auth_phone from auth.users u where u.id=p_user_id;
  if v_auth_phone is null then
    if p_fallback is null or pg_catalog.btrim(p_fallback)='' then raise exception 'contact_phone_required'; end if;
    v_phone:=private.normalize_egyptian_phone(p_fallback);
  else
    v_phone:=private.normalize_egyptian_phone(v_auth_phone);
  end if;
  if v_phone is null then raise exception 'invalid_phone'; end if;
  return v_phone;
end;
$$;
revoke all on function private.legal_phone(uuid,text)
  from public,anon,authenticated,service_role;

create function public.get_my_legal_entitlements()
returns table(
  can_create boolean,verified_pharmacies integer,
  requests_remaining_today integer,open_requests_remaining integer,
  direct_remaining_today integer,contact_phone_required boolean
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid()); v_constants record;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.profiles p where p.id=v_uid) then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='pharmacy_owner') then
    raise exception 'wrong_role';
  end if;
  select * into v_constants from private.legal_request_constants();
  return query select
    (select count(*) from public.pharmacies p where p.owner_id=v_uid and p.status='verified')>0,
    (select count(*)::integer from public.pharmacies p where p.owner_id=v_uid and p.status='verified'),
    greatest(0,v_constants.owner_daily_limit-(select count(*)::integer from public.legal_requests r
      where r.owner_id=v_uid and r.created_at>now()-interval '24 hours')),
    greatest(0,v_constants.owner_open_limit-(select count(*)::integer from public.legal_requests r
      where r.owner_id=v_uid and r.status='open')),
    greatest(0,v_constants.direct_daily_limit-(select count(*)::integer from public.legal_requests r
      where r.owner_id=v_uid and r.target_consultant_id is not null
        and r.created_at>now()-interval '24 hours')),
    not exists(select 1 from auth.users u where u.id=v_uid and nullif(pg_catalog.btrim(u.phone),'') is not null);
end;
$$;
revoke all on function public.get_my_legal_entitlements() from public,anon,authenticated;
grant execute on function public.get_my_legal_entitlements() to authenticated;

create function public.create_legal_request_draft(
  p_category text,p_urgency text,p_title text,p_description text,
  p_pharmacy_id uuid default null,p_target_consultant_id uuid default null,
  p_contact_phone text default null
) returns table(request_id uuid,upload_batch_id uuid)
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid:=(select auth.uid()); v_profile public.profiles%rowtype;
  v_pharmacy public.pharmacies%rowtype; v_constants record;
  v_title text; v_description text; v_governorate smallint;
  v_phone text; v_request_id uuid; v_batch uuid;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select p.* into v_profile from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='pharmacy_owner') then
    raise exception 'wrong_role';
  end if;
  if not exists(select 1 from public.pharmacies p where p.owner_id=v_uid and p.status='verified') then
    raise exception 'no_verified_pharmacy';
  end if;
  if not exists(select 1 from public.legal_specialties s where s.code=p_category and s.is_active) then
    raise exception 'invalid_category';
  end if;
  if p_urgency is null or p_urgency not in ('normal','urgent') then raise exception 'invalid_urgency'; end if;
  v_title:=private.validate_legal_text(p_title,5,100,'invalid_title');
  v_description:=private.validate_legal_text(p_description,20,2000,'invalid_description');
  if p_pharmacy_id is not null then
    select p.* into v_pharmacy from public.pharmacies p
    where p.id=p_pharmacy_id and p.owner_id=v_uid for update;
    if not found or v_pharmacy.status<>'verified' then raise exception 'pharmacy_not_found'; end if;
    v_governorate:=v_pharmacy.governorate_id;
  else
    v_governorate:=v_profile.governorate_id;
    if v_governorate is null then raise exception 'unknown_reference'; end if;
  end if;
  if p_target_consultant_id is not null and not exists(
    select 1 from public.consultant_profiles cp
    where cp.user_id=p_target_consultant_id and cp.is_listed and not cp.is_suspended
      and private.has_current_consultant_credential(cp.user_id)
  ) then raise exception 'unknown_reference'; end if;
  select * into v_constants from private.legal_request_constants();
  if (select count(*) from public.legal_requests r where r.owner_id=v_uid
      and r.created_at>now()-interval '24 hours')>=v_constants.owner_daily_limit then
    raise exception 'too_many_requests_today';
  end if;
  if (select count(*) from public.legal_requests r where r.owner_id=v_uid and r.status='open')>=v_constants.owner_open_limit then
    raise exception 'too_many_open_requests';
  end if;
  if p_target_consultant_id is not null and (select count(*) from public.legal_requests r
      where r.owner_id=v_uid and r.target_consultant_id is not null
        and r.created_at>now()-interval '24 hours')>=v_constants.direct_daily_limit then
    raise exception 'too_many_direct_inquiries';
  end if;
  v_phone:=private.legal_phone(v_uid,p_contact_phone);
  insert into public.legal_requests(
    owner_id,pharmacy_id,target_consultant_id,category,urgency,title,description,
    governorate_id,owner_contact_phone
  ) values(v_uid,p_pharmacy_id,p_target_consultant_id,p_category,p_urgency,
    v_title,v_description,v_governorate,v_phone)
  returning id,legal_requests.upload_batch_id into v_request_id,v_batch;
  insert into public.legal_request_audit(request_id,actor_id,action)
  values(v_request_id,v_uid,'created');
  return query select v_request_id,v_batch;
end;
$$;
revoke all on function public.create_legal_request_draft(text,text,text,text,uuid,uuid,text)
  from public,anon,authenticated;
grant execute on function public.create_legal_request_draft(text,text,text,text,uuid,uuid,text)
  to authenticated;

create function public.publish_legal_request(p_request_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid:=(select auth.uid()); v_request public.legal_requests%rowtype;
  v_constants record; v_count integer; v_bad boolean; v_gap boolean;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='pharmacy_owner') then raise exception 'wrong_role'; end if;
  if not exists(select 1 from public.pharmacies p where p.owner_id=v_uid and p.status='verified') then raise exception 'no_verified_pharmacy'; end if;
  select r.* into v_request from public.legal_requests r
  where r.id=p_request_id and r.owner_id=v_uid for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status<>'draft' then raise exception 'invalid_state'; end if;
  if v_request.pharmacy_id is not null and not exists(select 1 from public.pharmacies p
    where p.id=v_request.pharmacy_id and p.owner_id=v_uid and p.status='verified') then
    raise exception 'pharmacy_not_found';
  end if;
  if v_request.target_consultant_id is not null and not exists(
    select 1 from public.consultant_profiles cp
    where cp.user_id=v_request.target_consultant_id and cp.is_listed and not cp.is_suspended
      and private.has_current_consultant_credential(cp.user_id)
  ) then raise exception 'unknown_reference'; end if;
  select * into v_constants from private.legal_request_constants();
  if (select count(*) from public.legal_requests r where r.owner_id=v_uid and r.status='open')>=v_constants.owner_open_limit then
    raise exception 'too_many_open_requests';
  end if;
  select count(*)::integer,
    coalesce(bool_or(coalesce(o.metadata->>'mimetype','')<>'image/jpeg'),false)
  into v_count,v_bad from storage.objects o
  where o.bucket_id='pharmacist-verification'
    and o.name ~ ('^'||v_uid::text||'/'||v_request.upload_batch_id::text||'/page-[1-8]\.jpg$');
  select exists(
    select 1 from generate_series(1,8) n
    where exists(select 1 from storage.objects o where o.bucket_id='pharmacist-verification'
      and o.name=v_uid::text||'/'||v_request.upload_batch_id::text||'/page-'||n||'.jpg')
      and exists(select 1 from generate_series(1,n-1) prior
        where not exists(select 1 from storage.objects o where o.bucket_id='pharmacist-verification'
          and o.name=v_uid::text||'/'||v_request.upload_batch_id::text||'/page-'||prior||'.jpg'))
  ) into v_gap;
  if v_bad or v_gap then raise exception 'missing_files'; end if;
  update public.legal_requests r set status='open',attachment_count=v_count,
    published_at=now(),expires_at=now()+v_constants.open_window where r.id=p_request_id;
  insert into public.legal_request_audit(request_id,actor_id,action,data)
  values(p_request_id,v_uid,'published',jsonb_build_object('attachment_count',v_count));
end;
$$;
revoke all on function public.publish_legal_request(uuid) from public,anon,authenticated;
grant execute on function public.publish_legal_request(uuid) to authenticated;

create function public.cancel_legal_request(p_request_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid()); v_request public.legal_requests%rowtype;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='pharmacy_owner') then raise exception 'wrong_role'; end if;
  select r.* into v_request from public.legal_requests r where r.id=p_request_id and r.owner_id=v_uid for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request.status not in ('draft','open') then raise exception 'invalid_state'; end if;
  update public.legal_requests r set status='cancelled' where r.id=p_request_id;
  update public.legal_proposals p set status='rejected'
    where p.request_id=p_request_id and p.status='submitted';
  insert into public.legal_request_audit(request_id,actor_id,action) values(p_request_id,v_uid,'cancelled');
end;
$$;
revoke all on function public.cancel_legal_request(uuid) from public,anon,authenticated;
grant execute on function public.cancel_legal_request(uuid) to authenticated;

create function public.my_legal_requests(
  p_status text default null,p_limit integer default 20,
  p_after_created_at timestamptz default null,p_after_id uuid default null
) returns table(
  request_id uuid,category text,urgency text,title text,description text,
  governorate_id smallint,status text,pharmacy_id uuid,target_consultant_id uuid,
  attachment_count smallint,published_at timestamptz,expires_at timestamptz,
  matched_at timestamptz,completed_at timestamptz,created_at timestamptz
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='pharmacy_owner') then raise exception 'wrong_role'; end if;
  if p_status is not null and p_status not in ('draft','open','matched','completed','cancelled','expired') then raise exception 'invalid_filter'; end if;
  if p_limit is null or p_limit not between 1 and 100 or (p_after_created_at is null)<>(p_after_id is null) then raise exception 'invalid_filter'; end if;
  return query select r.id,r.category,r.urgency,r.title,r.description,r.governorate_id,
    r.status,r.pharmacy_id,r.target_consultant_id,r.attachment_count,r.published_at,
    r.expires_at,r.matched_at,r.completed_at,r.created_at
  from public.legal_requests r where r.owner_id=v_uid
    and (p_status is null or r.status=p_status)
    and (p_after_created_at is null or (r.created_at,r.id)<(p_after_created_at,p_after_id))
  order by r.created_at desc,r.id desc limit p_limit;
end;
$$;
revoke all on function public.my_legal_requests(text,integer,timestamptz,uuid) from public,anon,authenticated;
grant execute on function public.my_legal_requests(text,integer,timestamptz,uuid) to authenticated;

create function public.get_my_consultant_entitlements()
returns table(
  can_propose boolean,verification_state text,free_remaining integer,
  free_resets_at timestamptz,subscription_remaining bigint
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid()); v_constants record; v_first timestamptz; v_used integer;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.profiles p where p.id=v_uid) then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='legal_consultant') then raise exception 'wrong_role'; end if;
  select * into v_constants from private.consultant_proposal_constants();
  select count(*)::integer,min(p.created_at) into v_used,v_first from public.legal_proposals p
  where p.consultant_id=v_uid and p.quota_source='free' and p.created_at>now()-v_constants.free_window;
  return query select
    private.has_current_consultant_credential(v_uid),
    case when not exists(select 1 from public.consultant_credentials c where c.user_id=v_uid) then 'unverified'
      when exists(select 1 from public.consultant_credentials c where c.user_id=v_uid
        and c.expires_on<(now() at time zone 'Africa/Cairo')::date) then 'expired'
      else 'verified' end,
    greatest(0,v_constants.free_limit-v_used),
    case when v_used>=v_constants.free_limit then v_first+v_constants.free_window else null end,
    coalesce((select sum(s.proposals_limit-s.proposals_used) from public.subscriptions s
      join public.plans pl on pl.id=s.plan_id where s.user_id=v_uid and s.status='active'
      and s.starts_at<=now() and now()<s.ends_at and pl.audience='consultant'),0)::bigint;
end;
$$;
revoke all on function public.get_my_consultant_entitlements() from public,anon,authenticated;
grant execute on function public.get_my_consultant_entitlements() to authenticated;

create function public.list_legal_requests(
  p_category text default null,p_governorate_id smallint default null,
  p_urgency text default null,p_limit integer default 20,
  p_after_published_at timestamptz default null,p_after_id uuid default null
) returns table(
  request_id uuid,category text,urgency text,governorate_id smallint,title text,
  description text,attachment_count smallint,is_direct boolean,
  published_at timestamptz,expires_at timestamptz
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid()); v_verified boolean;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='legal_consultant') then raise exception 'wrong_role'; end if;
  if p_category is not null and not exists(select 1 from public.legal_specialties s where s.code=p_category and s.is_active) then raise exception 'invalid_filter'; end if;
  if p_governorate_id is not null and not exists(select 1 from public.governorates g where g.id=p_governorate_id and g.is_active) then raise exception 'invalid_filter'; end if;
  if p_urgency is not null and p_urgency not in ('normal','urgent') then raise exception 'invalid_filter'; end if;
  if p_limit is null or p_limit not between 1 and 100 or (p_after_published_at is null)<>(p_after_id is null) then raise exception 'invalid_filter'; end if;
  v_verified:=exists(select 1 from public.consultant_credentials c where c.user_id=v_uid
    and c.expires_on>=(now() at time zone 'Africa/Cairo')::date);
  return query select r.id,r.category,r.urgency,r.governorate_id,r.title,
    case when v_verified then r.description else null end,
    case when v_verified then r.attachment_count else null end,
    r.target_consultant_id is not null,r.published_at,r.expires_at
  from public.legal_requests r where r.status='open' and r.expires_at>now()
    and (r.target_consultant_id is null or r.target_consultant_id=v_uid)
    and (p_category is null or r.category=p_category)
    and (p_governorate_id is null or r.governorate_id=p_governorate_id)
    and (p_urgency is null or r.urgency=p_urgency)
    and (p_after_published_at is null or (r.published_at,r.id)<(p_after_published_at,p_after_id))
  order by r.published_at desc,r.id desc limit p_limit;
end;
$$;
revoke all on function public.list_legal_requests(text,smallint,text,integer,timestamptz,uuid)
  from public,anon,authenticated;
grant execute on function public.list_legal_requests(text,smallint,text,integer,timestamptz,uuid)
  to authenticated;

create function public.get_legal_request(p_request_id uuid)
returns table(
  request_id uuid,category text,urgency text,governorate_id smallint,title text,
  description text,attachment_count smallint,is_direct boolean,
  published_at timestamptz,expires_at timestamptz,status text
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid()); v_verified boolean;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='legal_consultant') then raise exception 'wrong_role'; end if;
  v_verified:=exists(select 1 from public.consultant_credentials c where c.user_id=v_uid
    and c.expires_on>=(now() at time zone 'Africa/Cairo')::date);
  return query select r.id,r.category,r.urgency,r.governorate_id,r.title,
    case when v_verified then r.description else null end,
    case when v_verified then r.attachment_count else null end,
    r.target_consultant_id is not null,r.published_at,r.expires_at,r.status
  from public.legal_requests r where r.id=p_request_id
    and r.status in ('open','matched','completed')
    and (r.target_consultant_id is null or r.target_consultant_id=v_uid)
    and (r.status='open' or exists(select 1 from public.legal_proposals p
      where p.id=r.matched_proposal_id and p.consultant_id=v_uid));
  if not found then raise exception 'request_not_found'; end if;
end;
$$;
revoke all on function public.get_legal_request(uuid) from public,anon,authenticated;
grant execute on function public.get_legal_request(uuid) to authenticated;

create function public.submit_legal_proposal(
  p_request_id uuid,p_message text,p_consent_share boolean,
  p_contact_phone text default null
) returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid:=(select auth.uid()); v_profile public.consultant_profiles%rowtype;
  v_request public.legal_requests%rowtype; v_message text; v_phone text;
  v_request_constants record; v_quota_constants record; v_free_used integer; v_source text; v_subscription_id uuid;
  v_proposal_id uuid; v_today date:=(now() at time zone 'Africa/Cairo')::date;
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
    if (select count(*) from public.legal_proposals p where p.request_id=p_request_id and p.status='submitted')>=v_request_constants.public_proposal_limit then
      raise exception 'proposal_limit_reached';
    end if;
    select * into v_quota_constants from private.consultant_proposal_constants();
    select count(*)::integer into v_free_used from public.legal_proposals p
      where p.consultant_id=v_uid and p.quota_source='free' and p.created_at>now()-v_quota_constants.free_window;
    if v_free_used<v_quota_constants.free_limit then v_source:='free';
    else
      select s.id into v_subscription_id from public.subscriptions s
      join public.plans pl on pl.id=s.plan_id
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
  insert into public.legal_proposals(
    request_id,consultant_id,message,rate_snapshot_piasters,consultant_snapshot,
    consultant_contact_phone,consented_at,quota_source,subscription_id
  ) values(p_request_id,v_uid,v_message,v_profile.hourly_rate_piasters,
    private.legal_consultant_snapshot(v_uid),v_phone,now(),v_source,v_subscription_id)
  returning id into v_proposal_id;
  return v_proposal_id;
exception when unique_violation then raise exception 'already_proposed';
end;
$$;
revoke all on function public.submit_legal_proposal(uuid,text,boolean,text)
  from public,anon,authenticated;
grant execute on function public.submit_legal_proposal(uuid,text,boolean,text) to authenticated;

create function public.owner_list_proposals(
  p_request_id uuid,p_limit integer default 20,
  p_after_created_at timestamptz default null,p_after_id uuid default null
) returns table(
  proposal_id uuid,status text,message text,full_name text,
  years_since_first_registration integer,rating_avg numeric,rating_count integer,
  is_new boolean,rate_snapshot_piasters integer,specialties jsonb,created_at timestamptz
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='pharmacy_owner') then raise exception 'wrong_role'; end if;
  if not exists(select 1 from public.legal_requests r where r.id=p_request_id and r.owner_id=v_uid) then raise exception 'request_not_found'; end if;
  if p_limit is null or p_limit not between 1 and 100 or (p_after_created_at is null)<>(p_after_id is null) then raise exception 'invalid_filter'; end if;
  return query select p.id,p.status,p.message,p.consultant_snapshot->>'full_name',
    (p.consultant_snapshot->>'years_since_first_registration')::integer,
    (p.consultant_snapshot->>'rating_avg')::numeric,
    (p.consultant_snapshot->>'rating_count')::integer,
    cp.first_verified_at>=now()-interval '7 days',p.rate_snapshot_piasters,
    p.consultant_snapshot->'specialties',p.created_at
  from public.legal_proposals p join public.consultant_profiles cp on cp.user_id=p.consultant_id
  where p.request_id=p_request_id
    and (p_after_created_at is null or (p.created_at,p.id)<(p_after_created_at,p_after_id))
  order by p.created_at desc,p.id desc limit p_limit;
end;
$$;
revoke all on function public.owner_list_proposals(uuid,integer,timestamptz,uuid)
  from public,anon,authenticated;
grant execute on function public.owner_list_proposals(uuid,integer,timestamptz,uuid) to authenticated;

create function public.choose_legal_proposal(p_proposal_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid()); v_request_id uuid; v_request public.legal_requests%rowtype;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='pharmacy_owner') then raise exception 'wrong_role'; end if;
  select p.request_id into v_request_id from public.legal_proposals p where p.id=p_proposal_id;
  if not found then raise exception 'proposal_not_found'; end if;
  select r.* into v_request from public.legal_requests r
    where r.id=v_request_id and r.owner_id=v_uid for update;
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
end;
$$;
revoke all on function public.choose_legal_proposal(uuid) from public,anon,authenticated;
grant execute on function public.choose_legal_proposal(uuid) to authenticated;

create function public.get_my_legal_match(p_request_id uuid)
returns table(
  request_id uuid,category text,urgency text,title text,description text,
  governorate_id smallint,attachment_count smallint,status text,pharmacy_name text,
  consultant_id uuid,consultant_public_data jsonb,counterpart_phone text
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  return query select r.id,r.category,r.urgency,r.title,r.description,r.governorate_id,r.attachment_count,r.status,
    case when p.consultant_id=v_uid then ph.name else null end,
    p.consultant_id,
    case when r.owner_id=v_uid then p.consultant_snapshot else null end,
    case when r.owner_id=v_uid then p.consultant_contact_phone else r.owner_contact_phone end
  from public.legal_requests r join public.legal_proposals p on p.id=r.matched_proposal_id
  left join public.pharmacies ph on ph.id=r.pharmacy_id
  where r.id=p_request_id and r.status in ('matched','completed')
    and (r.owner_id=v_uid or p.consultant_id=v_uid);
  if not found then raise exception 'forbidden'; end if;
end;
$$;
revoke all on function public.get_my_legal_match(uuid) from public,anon,authenticated;
grant execute on function public.get_my_legal_match(uuid) to authenticated;

create function public.mark_legal_completed(p_request_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid()); v_status text;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='pharmacy_owner') then raise exception 'wrong_role'; end if;
  select r.status into v_status from public.legal_requests r
    where r.id=p_request_id and r.owner_id=v_uid for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_status<>'matched' then raise exception 'invalid_state'; end if;
  update public.legal_requests r set status='completed',completed_at=now() where r.id=p_request_id;
  insert into public.legal_request_audit(request_id,actor_id,action) values(p_request_id,v_uid,'completed');
end;
$$;
revoke all on function public.mark_legal_completed(uuid) from public,anon,authenticated;
grant execute on function public.mark_legal_completed(uuid) to authenticated;

create function public.submit_legal_review(p_request_id uuid,p_stars integer,p_comment text default null)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid()); v_request public.legal_requests%rowtype; v_consultant uuid; v_comment text;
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
exception when unique_violation then raise exception 'already_reviewed';
end;
$$;
revoke all on function public.submit_legal_review(uuid,integer,text) from public,anon,authenticated;
grant execute on function public.submit_legal_review(uuid,integer,text) to authenticated;

create function public.withdraw_legal_proposal(p_proposal_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='legal_consultant') then raise exception 'wrong_role'; end if;
  update public.legal_proposals p set status='withdrawn'
    where p.id=p_proposal_id and p.consultant_id=v_uid and p.status='submitted';
  if not found then
    if not exists(select 1 from public.legal_proposals p where p.id=p_proposal_id and p.consultant_id=v_uid) then raise exception 'proposal_not_found'; end if;
    raise exception 'invalid_state';
  end if;
end;
$$;
revoke all on function public.withdraw_legal_proposal(uuid) from public,anon,authenticated;
grant execute on function public.withdraw_legal_proposal(uuid) to authenticated;

create function public.decline_direct_request(p_request_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid()); v_request public.legal_requests%rowtype; v_cp public.consultant_profiles%rowtype;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  perform 1 from public.profiles p where p.id=v_uid for update;
  if not found then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='legal_consultant') then raise exception 'wrong_role'; end if;
  select r.* into v_request from public.legal_requests r where r.id=p_request_id for update;
  if not found or v_request.target_consultant_id<>v_uid then raise exception 'request_not_found'; end if;
  if v_request.status<>'open' or v_request.expires_at<=now() then raise exception 'request_not_open'; end if;
  select cp.* into v_cp from public.consultant_profiles cp where cp.user_id=v_uid;
  insert into public.legal_proposals(request_id,consultant_id,message,rate_snapshot_piasters,
    consultant_snapshot,quota_source,status)
  values(p_request_id,v_uid,'declined',v_cp.hourly_rate_piasters,
    private.legal_consultant_snapshot(v_uid),'direct','declined');
exception when unique_violation then raise exception 'already_proposed';
end;
$$;
revoke all on function public.decline_direct_request(uuid) from public,anon,authenticated;
grant execute on function public.decline_direct_request(uuid) to authenticated;

create function public.my_legal_proposals(
  p_limit integer default 20,p_after_created_at timestamptz default null,p_after_id uuid default null
) returns table(
  proposal_id uuid,request_id uuid,request_title text,status text,message text,
  quota_source text,rate_snapshot_piasters integer,created_at timestamptz
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='legal_consultant') then raise exception 'wrong_role'; end if;
  if p_limit is null or p_limit not between 1 and 100 or (p_after_created_at is null)<>(p_after_id is null) then raise exception 'invalid_filter'; end if;
  return query select p.id,p.request_id,r.title,p.status,p.message,p.quota_source,p.rate_snapshot_piasters,p.created_at
  from public.legal_proposals p join public.legal_requests r on r.id=p.request_id
  where p.consultant_id=v_uid and (p_after_created_at is null or (p.created_at,p.id)<(p_after_created_at,p_after_id))
  order by p.created_at desc,p.id desc limit p_limit;
end;
$$;
revoke all on function public.my_legal_proposals(integer,timestamptz,uuid) from public,anon,authenticated;
grant execute on function public.my_legal_proposals(integer,timestamptz,uuid) to authenticated;

create function public.my_received_reviews(
  p_limit integer default 20,p_after_created_at timestamptz default null,p_after_request_id uuid default null
) returns table(
  request_id uuid,stars smallint,comment text,status text,
  reviewer_first_name text,governorate_name_ar text,governorate_name_en text,
  created_at timestamptz
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='legal_consultant') then raise exception 'wrong_role'; end if;
  if p_limit is null or p_limit not between 1 and 100 or (p_after_created_at is null)<>(p_after_request_id is null) then raise exception 'invalid_filter'; end if;
  return query select rv.request_id,rv.stars,rv.comment,rv.status,
    split_part(op.full_name,' ',1),g.name_ar,g.name_en,rv.created_at
  from public.legal_reviews rv join public.legal_requests r on r.id=rv.request_id
  join public.profiles op on op.id=rv.owner_id join public.governorates g on g.id=r.governorate_id
  where rv.consultant_id=v_uid
    and (p_after_created_at is null or (rv.created_at,rv.request_id)<(p_after_created_at,p_after_request_id))
  order by rv.created_at desc,rv.request_id desc limit p_limit;
end;
$$;
revoke all on function public.my_received_reviews(integer,timestamptz,uuid)
  from public,anon,authenticated;
grant execute on function public.my_received_reviews(integer,timestamptz,uuid) to authenticated;

create function private.require_legal_directory_owner()
returns uuid language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid());
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  if not exists(select 1 from public.profiles p where p.id=v_uid) then raise exception 'profile_missing'; end if;
  if not exists(select 1 from public.user_roles ur where ur.user_id=v_uid and ur.role='pharmacy_owner') then raise exception 'wrong_role'; end if;
  return v_uid;
end;
$$;
revoke all on function private.require_legal_directory_owner()
  from public,anon,authenticated,service_role;

create function public.list_consultants(
  p_specialty text default null,p_governorate_id smallint default null,
  p_min_rating numeric default null,p_max_rate_piasters integer default null,
  p_sort text default 'rating',p_limit integer default 20,
  p_after_rating numeric default null,p_after_created_at timestamptz default null,
  p_after_rate_piasters integer default null,p_after_id uuid default null
) returns table(
  consultant_id uuid,full_name text,governorate_name_ar text,governorate_name_en text,bio text,
  hourly_rate_piasters integer,years_since_first_registration integer,
  rating_avg numeric,rating_count integer,is_new boolean,specialties jsonb
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid;
begin
  v_uid:=private.require_legal_directory_owner();
  if p_specialty is not null and not exists(select 1 from public.legal_specialties s where s.code=p_specialty and s.is_active) then raise exception 'invalid_filter'; end if;
  if p_governorate_id is not null and not exists(select 1 from public.governorates g where g.id=p_governorate_id and g.is_active) then raise exception 'invalid_filter'; end if;
  if p_min_rating is not null and p_min_rating not between 0 and 5 then raise exception 'invalid_filter'; end if;
  if p_max_rate_piasters is not null and p_max_rate_piasters<0 then raise exception 'invalid_filter'; end if;
  if p_sort not in ('rating','newest','rate_asc') or p_limit is null or p_limit not between 1 and 100 then raise exception 'invalid_filter'; end if;
  if p_after_id is null and (p_after_rating is not null or p_after_created_at is not null or p_after_rate_piasters is not null)
     or p_after_id is not null and (
       p_sort='rating' and (p_after_rating is null or p_after_created_at is not null or p_after_rate_piasters is not null)
       or p_sort='newest' and (p_after_created_at is null or p_after_rating is not null or p_after_rate_piasters is not null)
       or p_sort='rate_asc' and (p_after_rate_piasters is null or p_after_rating is not null or p_after_created_at is not null)
     ) then
    raise exception 'invalid_filter';
  end if;
  return query
  select cp.user_id,p.full_name,g.name_ar,g.name_en,cp.bio,cp.hourly_rate_piasters,
    greatest(0,extract(year from (now() at time zone 'Africa/Cairo'))::integer-cp.bar_first_registration_year),
    cp.rating_avg,cp.rating_count,cp.first_verified_at>=now()-interval '7 days',
    coalesce((select jsonb_agg(cs.specialty_code order by ls.sort_order,cs.specialty_code)
      from public.consultant_specialties cs join public.legal_specialties ls on ls.code=cs.specialty_code
      where cs.user_id=cp.user_id),'[]'::jsonb)
  from public.consultant_profiles cp join public.profiles p on p.id=cp.user_id
  join public.consultant_credentials cc on cc.user_id=cp.user_id
  join public.governorates g on g.id=p.governorate_id
  where cp.is_listed and not cp.is_suspended
    and cc.expires_on>=(now() at time zone 'Africa/Cairo')::date
    and (p_specialty is null or exists(select 1 from public.consultant_specialties cs
      where cs.user_id=cp.user_id and cs.specialty_code=p_specialty))
    and (p_governorate_id is null or p.governorate_id=p_governorate_id)
    and (p_min_rating is null or cp.rating_avg>=p_min_rating)
    and (p_max_rate_piasters is null or cp.hourly_rate_piasters<=p_max_rate_piasters)
    and (p_after_id is null
      or p_sort='rating' and (cp.rating_avg<p_after_rating or cp.rating_avg=p_after_rating and cp.user_id>p_after_id)
      or p_sort='newest' and (cp.first_verified_at<p_after_created_at or cp.first_verified_at=p_after_created_at and cp.user_id>p_after_id)
      or p_sort='rate_asc' and (cp.hourly_rate_piasters>p_after_rate_piasters or cp.hourly_rate_piasters=p_after_rate_piasters and cp.user_id>p_after_id))
  order by
    case when p_sort='rating' then cp.rating_avg end desc,
    case when p_sort='newest' then cp.first_verified_at end desc,
    case when p_sort='rate_asc' then cp.hourly_rate_piasters end asc,
    cp.user_id asc
  limit p_limit;
end;
$$;
revoke all on function public.list_consultants(text,smallint,numeric,integer,text,integer,numeric,timestamptz,integer,uuid)
  from public,anon,authenticated;
grant execute on function public.list_consultants(text,smallint,numeric,integer,text,integer,numeric,timestamptz,integer,uuid)
  to authenticated;

create function public.get_consultant_public_profile(p_consultant_id uuid)
returns table(
  consultant_id uuid,full_name text,governorate_name_ar text,governorate_name_en text,bio text,
  hourly_rate_piasters integer,years_since_first_registration integer,
  rating_avg numeric,rating_count integer,is_new boolean,specialties jsonb
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid;
begin
  v_uid:=private.require_legal_directory_owner();
  return query select cp.user_id,p.full_name,g.name_ar,g.name_en,cp.bio,cp.hourly_rate_piasters,
    greatest(0,extract(year from (now() at time zone 'Africa/Cairo'))::integer-cp.bar_first_registration_year),
    cp.rating_avg,cp.rating_count,cp.first_verified_at>=now()-interval '7 days',
    coalesce((select jsonb_agg(cs.specialty_code order by ls.sort_order,cs.specialty_code)
      from public.consultant_specialties cs join public.legal_specialties ls on ls.code=cs.specialty_code
      where cs.user_id=cp.user_id),'[]'::jsonb)
  from public.consultant_profiles cp join public.profiles p on p.id=cp.user_id
  join public.consultant_credentials cc on cc.user_id=cp.user_id
  join public.governorates g on g.id=p.governorate_id
  where cp.user_id=p_consultant_id and cp.is_listed and not cp.is_suspended
    and cc.expires_on>=(now() at time zone 'Africa/Cairo')::date;
  if not found then raise exception 'unknown_reference'; end if;
end;
$$;
revoke all on function public.get_consultant_public_profile(uuid) from public,anon,authenticated;
grant execute on function public.get_consultant_public_profile(uuid) to authenticated;

create function public.list_consultant_reviews(
  p_consultant_id uuid,p_limit integer default 20,
  p_after_created_at timestamptz default null,p_after_request_id uuid default null
) returns table(
  request_id uuid,stars smallint,comment text,reviewer_first_name text,
  governorate_name_ar text,governorate_name_en text,created_at timestamptz
) language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid;
begin
  v_uid:=private.require_legal_directory_owner();
  if p_limit is null or p_limit not between 1 and 100 or (p_after_created_at is null)<>(p_after_request_id is null) then raise exception 'invalid_filter'; end if;
  if not exists(select 1 from public.consultant_profiles cp join public.consultant_credentials cc on cc.user_id=cp.user_id
    where cp.user_id=p_consultant_id and cp.is_listed and not cp.is_suspended
      and cc.expires_on>=(now() at time zone 'Africa/Cairo')::date) then raise exception 'unknown_reference'; end if;
  return query select rv.request_id,rv.stars,rv.comment,split_part(op.full_name,' ',1),
    g.name_ar,g.name_en,rv.created_at
  from public.legal_reviews rv join public.legal_requests r on r.id=rv.request_id
  join public.profiles op on op.id=rv.owner_id join public.governorates g on g.id=r.governorate_id
  where rv.consultant_id=p_consultant_id and rv.status='visible'
    and (p_after_created_at is null or (rv.created_at,rv.request_id)<(p_after_created_at,p_after_request_id))
  order by rv.created_at desc,rv.request_id desc limit p_limit;
end;
$$;
revoke all on function public.list_consultant_reviews(uuid,integer,timestamptz,uuid)
  from public,anon,authenticated;
grant execute on function public.list_consultant_reviews(uuid,integer,timestamptz,uuid) to authenticated;

create or replace function private.can_upload_verification_file(
  p_bucket_id text,p_object_name text
) returns boolean language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid()); v_batch uuid; v_slot text;
begin
  if v_uid is null or p_bucket_id<>'pharmacist-verification'
     or p_object_name !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(card-front|card-back|selfie|certificate|id-front|id-back|license|facade|authorization|bar-front|bar-back|proof|page-[1-8])[.]jpg$'
     or split_part(p_object_name,'/',1)<>v_uid::text then return false; end if;
  v_batch:=split_part(p_object_name,'/',2)::uuid; v_slot:=split_part(p_object_name,'/',3);
  return exists(select 1 from public.verification_requests r
    where r.user_id=v_uid and r.status='draft' and r.upload_batch_id=v_batch
      and r.challenge_expires_at>now() and private.verification_slot_allowed('practitioner',r.document_type,v_slot))
  or exists(select 1 from public.pharmacy_verification_requests r
    where r.user_id=v_uid and r.status='draft' and r.upload_batch_id=v_batch
      and r.challenge_expires_at>now() and private.verification_slot_allowed('pharmacy',r.applicant_relation,v_slot))
  or exists(select 1 from public.consultant_verification_requests r
    where r.user_id=v_uid and r.status='draft' and r.upload_batch_id=v_batch
      and r.challenge_expires_at>now() and private.verification_slot_allowed('consultant',null,v_slot))
  or exists(select 1 from public.legal_requests r cross join private.legal_request_constants() c
    where r.owner_id=v_uid and r.status='draft' and r.upload_batch_id=v_batch
      and r.created_at>now()-c.draft_window and v_slot~'^page-[1-8][.]jpg$');
end;
$$;
revoke all on function private.can_upload_verification_file(text,text)
  from public,anon,authenticated;
grant execute on function private.can_upload_verification_file(text,text) to authenticated;

create function private.can_read_legal_request_file(p_bucket_id text,p_object_name text)
returns boolean language plpgsql stable security definer set search_path = '' as $$
declare v_uid uuid:=(select auth.uid()); v_owner uuid; v_batch uuid;
begin
  if v_uid is null or p_bucket_id<>'pharmacist-verification'
     or p_object_name !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/page-[1-8][.]jpg$' then return false; end if;
  v_owner:=split_part(p_object_name,'/',1)::uuid;
  v_batch:=split_part(p_object_name,'/',2)::uuid;
  return exists(select 1 from public.legal_requests r
    join public.legal_proposals p on p.id=r.matched_proposal_id
    where r.owner_id=v_owner and r.upload_batch_id=v_batch
      and r.status in ('matched','completed') and r.files_deleted_at is null
      and p.consultant_id=v_uid and p.status='chosen');
end;
$$;
revoke all on function private.can_read_legal_request_file(text,text)
  from public,anon,authenticated;
grant execute on function private.can_read_legal_request_file(text,text) to authenticated;
create policy legal_request_objects_select_chosen_consultant on storage.objects
  for select to authenticated using (private.can_read_legal_request_file(bucket_id,name));

create or replace function private.list_purgeable_verification_files(p_limit integer default 100)
returns setof text language sql stable security definer set search_path = '' as $$
  select o.name from storage.objects o
  where o.bucket_id='pharmacist-verification'
    and not exists(select 1 from public.verification_requests r where o.name in (
      r.user_id::text||'/'||r.upload_batch_id::text||'/card-front.jpg',r.user_id::text||'/'||r.upload_batch_id::text||'/card-back.jpg',
      r.user_id::text||'/'||r.upload_batch_id::text||'/selfie.jpg',r.user_id::text||'/'||r.upload_batch_id::text||'/certificate.jpg')
      and (r.status='pending' or r.status='draft' and r.challenge_expires_at>now()-interval '1 hour'))
    and not exists(select 1 from public.pharmacy_verification_requests r where o.name in (
      r.user_id::text||'/'||r.upload_batch_id::text||'/id-front.jpg',r.user_id::text||'/'||r.upload_batch_id::text||'/id-back.jpg',
      r.user_id::text||'/'||r.upload_batch_id::text||'/license.jpg',r.user_id::text||'/'||r.upload_batch_id::text||'/facade.jpg',
      r.user_id::text||'/'||r.upload_batch_id::text||'/authorization.jpg')
      and (r.status='pending' or r.status='draft' and r.challenge_expires_at>now()-interval '1 hour'))
    and not exists(select 1 from public.consultant_verification_requests r where o.name in (
      r.user_id::text||'/'||r.upload_batch_id::text||'/bar-front.jpg',r.user_id::text||'/'||r.upload_batch_id::text||'/bar-back.jpg',
      r.user_id::text||'/'||r.upload_batch_id::text||'/selfie.jpg',r.user_id::text||'/'||r.upload_batch_id::text||'/proof.jpg')
      and (r.status='pending' or r.status='draft' and r.challenge_expires_at>now()-interval '1 hour'))
    and not exists(select 1 from public.legal_requests r cross join private.legal_request_constants() c
      where o.name~('^'||r.owner_id::text||'/'||r.upload_batch_id::text||'/page-[1-8][.]jpg$')
        and (r.status in ('open','matched')
          or r.status='draft' and r.created_at>now()-c.draft_window
          or r.status='cancelled' and r.published_at is null and r.created_at>now()-c.draft_window
          or r.status in ('completed','expired') and r.updated_at>now()-c.file_retention
          or r.status='cancelled' and r.published_at is not null and r.updated_at>now()-c.file_retention))
  order by o.name limit least(1000,greatest(1,coalesce(p_limit,100)));
$$;
revoke all on function private.list_purgeable_verification_files(integer)
  from public,anon,authenticated,service_role;
grant execute on function private.list_purgeable_verification_files(integer) to service_role;

create or replace function public.list_purgeable_verification_files(p_limit integer default 100)
returns setof text language sql security invoker set search_path = '' as $$
  select * from private.list_purgeable_verification_files(p_limit);
$$;
revoke all on function public.list_purgeable_verification_files(integer)
  from public,anon,authenticated,service_role;
grant execute on function public.list_purgeable_verification_files(integer) to service_role;

create function private.mark_legal_request_files_purged(p_limit integer default 100)
returns integer language plpgsql security definer set search_path = '' as $$
declare v_row record; v_count integer:=0; v_constants record;
begin
  select * into v_constants from private.legal_request_constants();
  for v_row in select r.id,r.owner_id,r.upload_batch_id from public.legal_requests r
    where r.files_deleted_at is null
      and (r.status='draft' and r.created_at<=now()-v_constants.draft_window
        or r.status='cancelled' and r.published_at is null and r.created_at<=now()-v_constants.draft_window
        or r.status in ('completed','expired') and r.updated_at<=now()-v_constants.file_retention
        or r.status='cancelled' and r.published_at is not null and r.updated_at<=now()-v_constants.file_retention)
      and not exists(select 1 from storage.objects o where o.bucket_id='pharmacist-verification'
        and o.name like r.owner_id::text||'/'||r.upload_batch_id::text||'/%')
    order by r.updated_at,r.id limit least(500,greatest(0,coalesce(p_limit,100)))
  loop
    perform 1 from public.profiles p where p.id=v_row.owner_id for update;
    perform 1 from public.legal_requests r where r.id=v_row.id for update;
    if exists(select 1 from public.legal_requests r where r.id=v_row.id and r.files_deleted_at is null
      and (r.status='draft' and r.created_at<=now()-v_constants.draft_window
        or r.status='cancelled' and r.published_at is null and r.created_at<=now()-v_constants.draft_window
        or r.status in ('completed','expired') and r.updated_at<=now()-v_constants.file_retention
        or r.status='cancelled' and r.published_at is not null and r.updated_at<=now()-v_constants.file_retention)
      and not exists(select 1 from storage.objects o where o.bucket_id='pharmacist-verification'
        and o.name like r.owner_id::text||'/'||r.upload_batch_id::text||'/%')) then
      update public.legal_requests set files_deleted_at=now() where id=v_row.id;
      insert into public.legal_request_audit(request_id,actor_id,action)
        values(v_row.id,'00000000-0000-0000-0000-000000000000','files_purged');
      v_count:=v_count+1;
    end if;
  end loop;
  return v_count;
end;
$$;
revoke all on function private.mark_legal_request_files_purged(integer)
  from public,anon,authenticated,service_role;
grant execute on function private.mark_legal_request_files_purged(integer) to service_role;

create or replace function public.mark_verification_files_purged(p_limit integer default 100)
returns integer language plpgsql security invoker set search_path = '' as $$
declare v_limit integer:=least(500,greatest(1,coalesce(p_limit,100))); v_core integer; v_legal integer:=0;
begin
  v_core:=private.mark_verification_files_purged(v_limit);
  if v_core<v_limit then v_legal:=private.mark_legal_request_files_purged(v_limit-v_core); end if;
  return v_core+v_legal;
end;
$$;
revoke all on function public.mark_verification_files_purged(integer)
  from public,anon,authenticated,service_role;
grant execute on function public.mark_verification_files_purged(integer) to service_role;

create function private.expire_legal_requests(p_limit integer default 100)
returns integer language plpgsql security definer set search_path = '' as $$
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
    if v_row.status='open' and exists(select 1 from public.legal_requests r where r.id=v_row.id and r.status='open' and r.expires_at<=now()) then
      update public.legal_requests set status='expired' where id=v_row.id;
      update public.legal_proposals set status='rejected' where request_id=v_row.id and status='submitted';
      insert into public.legal_request_audit(request_id,actor_id,action)
        values(v_row.id,'00000000-0000-0000-0000-000000000000','expired');
      v_count:=v_count+1;
    elsif v_row.status='draft' and exists(select 1 from public.legal_requests r where r.id=v_row.id
      and r.status='draft' and r.created_at<=now()-v_constants.draft_window) then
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

create function public.expire_legal_requests(p_limit integer default 100)
returns integer language sql security invoker set search_path = '' as $$
  select private.expire_legal_requests(p_limit);
$$;
revoke all on function public.expire_legal_requests(integer)
  from public,anon,authenticated,service_role;
grant execute on function public.expire_legal_requests(integer) to service_role;
