-- Step 10b: bounded service-only retention cleanup for notification data.

create index idx_notification_deliveries_retention
  on public.notification_deliveries (updated_at,id)
  where status in ('sent','dead');
create index idx_notifications_retention_read
  on public.notifications (read_at,id)
  where read_at is not null;
create index idx_notifications_retention_created
  on public.notifications (created_at,id);
create index idx_notification_push_daily_usage_date
  on public.notification_push_daily_usage (usage_date,user_id);

create function private.cleanup_old_notifications(p_limit integer default 100)
returns table (
  deliveries_deleted integer,
  notifications_deleted integer,
  usage_deleted integer
) language plpgsql security definer set search_path = '' as $$
declare
  v_limit integer := least(greatest(coalesce(p_limit,100),1),500);
begin
  with candidates as (
    select d.id
    from public.notification_deliveries as d
    where d.status in ('sent','dead')
      and d.updated_at < now() - interval '14 days'
    order by d.updated_at,d.id
    for update skip locked
    limit v_limit
  )
  delete from public.notification_deliveries as d
  using candidates as c where d.id=c.id;
  get diagnostics deliveries_deleted = row_count;

  with candidates as (
    select n.id
    from public.notifications as n
    where (
      (n.read_at is not null and n.read_at < now() - interval '90 days')
      or n.created_at < now() - interval '180 days'
    ) and not exists (
      select 1 from public.notification_deliveries as d
      where d.notification_id=n.id
        and d.status in ('pending','processing','retry')
    )
    order by n.created_at,n.id
    for update skip locked
    limit v_limit
  )
  delete from public.notifications as n
  using candidates as c where n.id=c.id;
  get diagnostics notifications_deleted = row_count;

  with candidates as (
    select u.user_id,u.usage_date
    from public.notification_push_daily_usage as u
    where u.usage_date < (now() at time zone 'Africa/Cairo')::date - 45
    order by u.usage_date,u.user_id
    for update skip locked
    limit v_limit
  )
  delete from public.notification_push_daily_usage as u
  using candidates as c
  where u.user_id=c.user_id and u.usage_date=c.usage_date;
  get diagnostics usage_deleted = row_count;

  return next;
end;
$$;
revoke all on function private.cleanup_old_notifications(integer)
  from public, anon, authenticated;
grant execute on function private.cleanup_old_notifications(integer)
  to service_role;

create function public.cleanup_old_notifications(p_limit integer default 100)
returns table (
  deliveries_deleted integer,
  notifications_deleted integer,
  usage_deleted integer
) language sql set search_path = '' as $$
  select c.deliveries_deleted,c.notifications_deleted,c.usage_deleted
  from private.cleanup_old_notifications(p_limit) as c;
$$;
revoke all on function public.cleanup_old_notifications(integer)
  from public, anon, authenticated;
grant execute on function public.cleanup_old_notifications(integer)
  to service_role;
