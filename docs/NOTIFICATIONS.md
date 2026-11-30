# Notifications: Steps 10a through 10c

## Scope

Step 10a adds a durable authenticated inbox, per-category push preferences,
sensitive FCM token storage, and a transactional delivery outbox. It creates
events for new applications, application status changes, and practitioner or
pharmacy verification decisions.

Step 10b adds the scheduled FCM HTTP v1 sender and bounded retention cleanup.
Step 10c adds the Android Flutter integration, authenticated inbox, preference
controls, unread badge, and validated notification-tap routing.

Step 11a hard account deletion cascades the deleting user's preferences,
tokens, inbox rows, daily usage and deliveries. Its full-erasure trigger also
removes another user's inbox event when that event points to an application
erased by applicant or pharmacy-owner account deletion.

## Step 10c Android client

Firebase is initialized first, then Awesome Notifications creates the
`job_updates` and `account_updates` channels exactly once. Both channels use
default importance, sound, vibration, private lock-screen visibility, and no
full-screen intent. The FCM add-on is initialized with static entry-point
callbacks. Debug logging is disabled so registration tokens cannot be emitted
by the notification libraries.

The app does not ask for notification permission at cold start. The user opens
Notification preferences, enables push, sees a localized explanation, and
then chooses whether to continue to the Android permission prompt. A denied
permission displays an open-settings action. Disabling push updates the server
preference but does not hide or disable the inbox.

The current FCM token is held only in process memory by app code. It is
registered through `register_device_token` only while a Supabase user is
authenticated: on authenticated startup, login, and token refresh. Sign-out
first calls `unregister_device_token` while the session is valid, then asks the
native provider to delete its token, and finally signs out of Supabase.
Registration failures neither block startup nor sign the user out.

Remote payloads are treated as untrusted. The parser accepts only the four
documented event types, exact allowlisted keys, valid UUIDs, and known status
codes. Taps use existing authenticated routes; application status changes and
any invalid or unsupported destination fall back to the inbox. Notification
IDs are de-duplicated in process to avoid repeated navigation. Background
actions cross to the main isolate through a named port and never retain a
`BuildContext`.

The inbox reads through the Step 10a RPCs only. It uses 20-row keyset pages,
preserves the server's raw `created_at` value, guards concurrent pagination,
and de-duplicates by notification ID. The Home badge reads only the unread
count RPC and refreshes after returning from the inbox or resuming the app.

`awesome_notifications` and `awesome_notifications_fcm` are pinned at
`0.12.1`. Their current dependency constraints require `firebase_core 4.x`, so
the direct Firebase Core dependency is `4.15.0`. The Android `applicationId`
remains `com.medarkan.app`; the existing Kotlin namespace remains
`com.example.medarkan` because Android permits it to differ and changing it is
not required for Firebase registration.

### Required real-device checks

Use an Android 13-or-later device and an authenticated disposable dev account:

1. Confirm no permission prompt appears on cold start.
2. Enable push in preferences, accept permission, and confirm all four event
   categories arrive in foreground, background, and terminated states.
3. Tap each notification and confirm a single safe navigation; malformed data
   must open the inbox.
4. Deny permission, retry, and use the open-settings action after a permanent
   denial.
5. Confirm the Home badge, pull-to-refresh, pagination, mark-one, mark-all, and
   preference toggles in Arabic RTL and English at 2.0 text scale.
6. Sign out, then generate an event for that former account and verify the
   device receives no notification.

These checks require the Step 10b function, secrets, Cron job, and FCM API to
be configured remotely. Automated Flutter tests and an APK build do not prove
real FCM delivery. iOS and its Notification Service Extension remain deferred.

## Privacy model

All five notification tables have RLS enabled and no client table grants or
policies. Authenticated users interact only through narrow security-definer
RPCs. Service-role delivery RPCs are not executable by authenticated users.

FCM tokens are treated as secrets: they are never returned to an authenticated
client, included in an inbox row, or logged. A notification contains only its
type, the authorized entity UUID, routing codes, and timestamps. It never
contains a name, phone, email, credential number, reviewer reason, or evidence
path. Step 10b must keep lock-screen text generic and must not add sensitive
fields to the FCM payload.

## Tables

### `public.notification_preferences`

One optional row per user. Missing rows resolve to enabled defaults. The master
`push_enabled` flag and the three category flags affect push delivery only;
they never suppress the authenticated inbox.

### `public.device_tokens`

Stores unique Android FCM registration tokens with their current user and
`last_seen_at`. Registering the same token under another signed-in user moves
it to that user and deletes queued deliveries belonging to the former user.
This prevents a shared device from receiving a former account's pending push.
Composite owner foreign keys and a token row lock prevent a concurrent enqueue
from attaching an old account's notification to the token after reassignment.

### `public.notifications`

Durable inbox rows with a globally unique server event key. The event key makes
event creation idempotent but is never returned to the app. Newest-first lists
use `(created_at, id)` keyset pagination and preserve the raw server timestamp
as the next cursor.

Supported event types are:

- `new_application`
- `application_status_changed`
- `practitioner_verification_decided`
- `pharmacy_verification_decided`
- `urgent_request_new`
- `urgent_payment_confirmed`
- `urgent_response_received`
- `urgent_response_chosen`
- `urgent_response_not_chosen`
- `urgent_request_cancelled`
- `urgent_request_expired`

Urgent events carry only `request_id` in addition to the standard
`notification_id`, `event_type`, and `entity_id` payload keys. New urgent
requests are limited to three pushes per recipient per Cairo day and 100
recipients per request, least recently notified first. Every response creates
an inbox row for the owner, while pushes are throttled to one per request every
two minutes. Not-chosen events are inbox-only.

### `public.notification_deliveries`

One outbox row per notification and device token. A service worker claims due
rows with `for update skip locked`, a five-minute lease, and a maximum of five
attempts. Outcomes are `sent`, `retry`, `unregistered`, or `permanent`.
Unregistered outcomes delete the device token and cascade its queued rows.

### `public.notification_push_daily_usage`

Atomic per-user counters for the Africa/Cairo calendar day. Only noisy
`new_application` pushes are capped, at 20 per day. All inbox rows are retained,
and application-status and verification-decision pushes bypass this cap.

## Event creation

Database triggers enqueue inbox and delivery rows in the same transaction as
the source event:

- Application insert notifies the denormalized job owner.
- Status changes to `shortlisted`, `rejected`, or `hired` notify the applicant.
- Decision audit inserts notify the practitioner or pharmacy owner.
- Applicant withdrawal deliberately creates no owner push in the MVP.

Audit IDs are part of verification event keys, so a reused verification request
can notify again after a later resubmission decision without creating duplicates
for the same audit action.

## Client RPCs

- `register_device_token(p_token, p_platform)`
- `unregister_device_token(p_token)`
- `get_my_notification_preferences()`
- `update_my_notification_preferences(...)`
- `list_my_notifications(p_limit, p_after_created_at, p_after_id)`
- `get_my_unread_notification_count()`
- `mark_notification_read(p_notification_id)`
- `mark_all_notifications_read()`

Stable client errors are `unauthorized`, `invalid_platform`, `invalid_token`,
`invalid_preferences`, `invalid_filter`, and `notification_not_found`.

## Service RPCs

- `claim_push_deliveries(p_limit)` clamps its batch size to 1 through 100,
  recovers expired leases, and returns only delivery data needed by Step 10b.
- `complete_push_delivery(p_delivery_id, p_outcome)` applies terminal, retry,
  or token-removal behavior. Stable errors are `invalid_outcome`,
  `delivery_not_found`, and `invalid_state`.

Only `service_role` can execute these public wrappers and their private
implementations.

## Verification status

The pgTAP suite and SQL Editor checks are provided. They require a database
environment and were not executed during implementation because Docker is not
available and no remote Supabase project was accessed.

## Step 10b push worker

`send-push-notifications` accepts authenticated cron POST requests through the
`x-push-secret` header. It claims at most 10 deliveries and sends at most five
requests concurrently. Invalid-token outcomes are completed first so deleting
a token safely cascades its other claimed deliveries. Network calls have an
eight-second timeout. The response and logs contain categories and counts
only; FCM tokens, OAuth tokens, user data, and provider response bodies are
never logged.

The worker uses FCM HTTP v1 and a short-lived OAuth token generated from
`FIREBASE_SERVICE_ACCOUNT_JSON`. Its data payload follows Awesome
Notifications' stringified `content` format. Route data is restricted to the
notification, event, entity, job, pharmacy, and status identifiers already
stored by Step 10a. Lock-screen titles and bodies remain generic.

FCM outcomes are handled as follows:

- Success marks the delivery sent.
- `UNREGISTERED`, or an FCM-specific invalid registration response, removes
  the device token and its queued deliveries.
- Authentication, quota, timeout, network, and server failures retry through
  the database's bounded exponential backoff.
- Other invalid requests are permanent failures.

The worker also invokes bounded cleanup. Terminal deliveries older than 14
days are removed. Read inbox entries older than 90 days and all inbox entries
older than 180 days are removed only when they have no pending, processing, or
retry delivery. Daily push counters older than 45 days are removed. The Step 13
cron also invokes `cleanup_urgent_notification_usage` for the separate urgent
push counters. Each class is deleted in bounded batches.

## Step 10b dev deployment

1. Apply `20261021000001_notification_cleanup_rpc.sql` to dev and run
   `step10b_notification_cleanup.test.sql` in a database test environment.
2. Create a Firebase Android app only after choosing the final Android
   application ID. Enable the Firebase Cloud Messaging API and create a
   narrowly scoped service account allowed to send FCM messages.
3. Generate a random secret from at least 32 bytes. Store that value as
   `PUSH_CRON_SECRET` and store the full service-account JSON as
   `FIREBASE_SERVICE_ACCOUNT_JSON` through Supabase project secrets. Never put
   either value in the app, SQL files, shell history, logs, or the repository.
4. Deploy `send-push-notifications` to dev and confirm its function-specific
   `verify_jwt = false` setting from `supabase/config.toml` was deployed.
5. Replace the placeholders only in a local copy of
   `step10b_cron_setup.sql`, run it in the dev SQL Editor, and discard the
   filled copy. It stores the function URL and cron secret in Vault and invokes
   the worker every minute.
6. Trigger each supported event with disposable dev accounts and verify one
   generic push, the matching inbox row, and the terminal delivery state.
   Then run `step10b_manual_checks.sql`.

The setup must be repeated independently for production with different
Firebase credentials and a different cron secret. To disable dev sending, run
`select cron.unschedule('send-push-notifications-dev');`. Rotate the Edge
Function secret and its Vault copy together if either may have been exposed.
