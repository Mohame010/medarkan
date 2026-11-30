-- Step 10a: durable notification inbox, preferences, device tokens, and push outbox.

create table public.notification_preferences (
  user_id uuid primary key references auth.users(id) on delete cascade,
  push_enabled boolean not null default true,
  new_application_push boolean not null default true,
  application_status_push boolean not null default true,
  verification_push boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger set_notification_preferences_updated_at
  before update on public.notification_preferences
  for each row execute function private.set_updated_at();

alter table public.notification_preferences enable row level security;
revoke all on public.notification_preferences
  from public, anon, authenticated, service_role;

create table public.device_tokens (
  id uuid primary key default extensions.gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  token text not null,
  platform text not null check (platform = 'android'),
  created_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  constraint device_tokens_token_length_check
    check (char_length(token) between 20 and 4096),
  constraint uq_device_tokens_token unique (token),
  constraint uq_device_tokens_id_user unique (id, user_id)
);

create index idx_device_tokens_user_id
  on public.device_tokens (user_id, last_seen_at desc);

alter table public.device_tokens enable row level security;
revoke all on public.device_tokens
  from public, anon, authenticated, service_role;

create table public.notifications (
  id uuid primary key default extensions.gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  event_type text not null check (event_type in (
    'new_application', 'application_status_changed',
    'practitioner_verification_decided', 'pharmacy_verification_decided'
  )),
  entity_id uuid not null,
  event_key text not null,
  data jsonb not null default '{}'::jsonb
    check (jsonb_typeof(data) = 'object'),
  push_enqueued boolean not null default false,
  read_at timestamptz,
  created_at timestamptz not null default now(),
  constraint notifications_event_key_length_check
    check (char_length(event_key) between 1 and 200),
  constraint uq_notifications_event_key unique (event_key),
  constraint uq_notifications_id_user unique (id, user_id)
);

create index idx_notifications_user_keyset
  on public.notifications (user_id, created_at desc, id desc);
create index idx_notifications_user_unread
  on public.notifications (user_id, created_at desc, id desc)
  where read_at is null;

alter table public.notifications enable row level security;
revoke all on public.notifications
  from public, anon, authenticated, service_role;

create table public.notification_push_daily_usage (
  user_id uuid not null references auth.users(id) on delete cascade,
  usage_date date not null,
  push_count integer not null default 0 check (push_count >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, usage_date)
);

alter table public.notification_push_daily_usage enable row level security;
revoke all on public.notification_push_daily_usage
  from public, anon, authenticated, service_role;

create table public.notification_deliveries (
  id uuid primary key default extensions.gen_random_uuid(),
  notification_id uuid not null,
  device_token_id uuid not null,
  user_id uuid not null,
  status text not null default 'pending'
    check (status in ('pending', 'processing', 'retry', 'sent', 'dead')),
  attempts smallint not null default 0 check (attempts between 0 and 5),
  next_attempt_at timestamptz not null default now(),
  lease_expires_at timestamptz,
  sent_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint uq_notification_deliveries_notification_token
    unique (notification_id, device_token_id),
  constraint notification_deliveries_notification_owner_fk
    foreign key (notification_id,user_id)
    references public.notifications(id,user_id) on delete cascade,
  constraint notification_deliveries_token_owner_fk
    foreign key (device_token_id,user_id)
    references public.device_tokens(id,user_id) on delete cascade,
  constraint notification_deliveries_lease_check check (
    (status = 'processing' and lease_expires_at is not null)
    or (status <> 'processing' and lease_expires_at is null)
  ),
  constraint notification_deliveries_sent_check check (
    (status = 'sent' and sent_at is not null)
    or (status <> 'sent' and sent_at is null)
  )
);

create index idx_notification_deliveries_claim
  on public.notification_deliveries (next_attempt_at, id)
  where status in ('pending', 'retry', 'processing');
create index idx_notification_deliveries_notification_id
  on public.notification_deliveries (notification_id);
create index idx_notification_deliveries_device_token_id
  on public.notification_deliveries (device_token_id);
create index idx_notification_deliveries_user_id
  on public.notification_deliveries (user_id);

create trigger set_notification_deliveries_updated_at
  before update on public.notification_deliveries
  for each row execute function private.set_updated_at();

alter table public.notification_deliveries enable row level security;
revoke all on public.notification_deliveries
  from public, anon, authenticated, service_role;

comment on table public.notifications is
  'Authenticated inbox records. Clients access them only through RPCs.';
comment on column public.notifications.event_key is
  'Server-generated idempotency key; never returned to clients.';
comment on table public.device_tokens is
  'Sensitive FCM registration tokens. No direct client table access.';
comment on table public.notification_deliveries is
  'Service-only transactional push outbox with bounded retries.';
