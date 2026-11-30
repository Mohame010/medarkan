# Med Arkan Step 10c Handoff

Last updated: 2026-10-22. This is an operational handoff for a new AI chat. It
contains no secret values. The repository and the owner's newest explicit
message override this document if they conflict.

## How to use this handoff

1. Attach this file and `STEP10C_PROMPT.md` to the new chat.
2. Tell the agent: "Read both files and continue from Step 10c. Return a plan
   and dependency proposal only; do not edit yet."
3. Review the plan, then explicitly approve before implementation.
4. Do not treat an agent proposal as owner approval.

The ready-to-paste implementation prompt is in `STEP10C_PROMPT.md`.

## Project essentials

Med Arkan is an Arabic-first, bilingual pharmacy jobs marketplace for Egypt.
Roles are `intern`, `pharmacist`, and `pharmacy_owner`; one person may hold
multiple roles. Unverified users can browse, while verified credentials are
required to apply and a verified pharmacy is required to publish. Android is
first; iOS is deferred. The budget is small and the backend is Supabase.

Stack and constraints:

- Flutter 3.35.1, Dart 3.9.0, minSdk 24.
- Supabase Auth, Postgres/RLS/RPC, Storage, Edge Functions, pg_cron, pg_net,
  Vault and PostGIS.
- Cubit/Bloc, get_it and go_router. No build_runner/code-generation stack.
- Architecture is presentation -> domain -> data. Cubits use use cases only.
- Arabic RTL is primary; all UI strings belong in both ARB files.
- Read `.agents/rules/` and `.agents/workflows/code-review.md`; those files are
  authoritative. No emojis anywhere.

## Workflow

- A task begins with a detailed prompt.
- The coding agent reads the repo and returns a plan only.
- The owner reviews or obtains a critical review of that plan.
- Only an explicit owner message approves implementation.
- Database work is applied and tested remotely by the owner. The coding agent
  does not touch a remote Supabase/Firebase project or claim device results.
- New Flutter dependencies require the full proposal in
  `.agents/rules/00-core.md`, approval, then `flutter pub add`.
- After implementation: analyze, tests, self-review, mandatory code review,
  honest reporting of anything not executed.

## Step 10a: database notifications

Implemented in:

- `20261020000002_notification_tables.sql`
- `20261020000003_notification_rpcs.sql`
- `20261020000004_notification_inbox_rpcs.sql`
- `20261020000005_notification_delivery_rpcs.sql`
- `20261020000006_notification_events.sql`
- `supabase/tests/step10a_notifications.test.sql`
- `supabase/verification/step10a_manual_checks.sql`

The owner confirmed Step 10a was applied/tested before Step 10b started.

Tables are private behind RLS and RPCs: `notification_preferences`,
`device_tokens`, `notifications`, `notification_push_daily_usage`, and
`notification_deliveries`. Direct client table access is revoked.

Client RPCs:

- `register_device_token(p_token, p_platform)`
- `unregister_device_token(p_token)`
- `get_my_notification_preferences()`
- `update_my_notification_preferences(...)`
- `list_my_notifications(p_limit, p_after_created_at, p_after_id)`
- `get_my_unread_notification_count()`
- `mark_notification_read(p_notification_id)`
- `mark_all_notifications_read()`

Events are `new_application`, `application_status_changed`,
`practitioner_verification_decided`, and
`pharmacy_verification_decided`. New-application pushes are capped at 20 per
user per Africa/Cairo day; inbox creation and important status pushes are not
capped. Inbox data contains IDs/status codes only, never names, contact data,
rejection reasons, or evidence paths.

## Step 10b: FCM sender

Implemented locally in `supabase/functions/send-push-notifications/` and
configured with `verify_jwt = false` in `supabase/config.toml`. Authentication
uses a constant-time `x-push-secret` comparison. The service account creates a
short-lived OAuth token with Web Crypto and sends through FCM HTTP v1.

Behavior:

- Claims at most 10 deliveries and sends at most five concurrently.
- Uses generic Arabic/English titles and bodies.
- Sends Awesome Notifications stringified `content` data.
- Channel keys are exactly `job_updates` and `account_updates`.
- Removes tokens on `UNREGISTERED` or a locally validated FCM-specific invalid
  registration result.
- Retries network, timeout, authentication, quota and server failures through
  the database's bounded retry behavior.
- Logs only category names and returns counts only.
- Never logs FCM/OAuth tokens, service-account data or provider bodies.

Step 10b also adds
`20261021000001_notification_cleanup_rpc.sql`: terminal deliveries older than
14 days, read inbox rows older than 90 days, all inbox rows older than 180 days
when no active delivery remains, and daily counters older than 45 days are
cleaned in bounded batches.

Local validation completed during implementation:

- `flutter analyze`: passed.
- Full Flutter suite: 229 tests passed.
- Push TypeScript logic: 8 tests passed through Node's TypeScript stripping
  runtime because Deno was unavailable.
- Existing purge logic after extracting shared constant-time comparison:
  8 tests passed.
- pgTAP, remote deployment, Cron and real FCM delivery were not verified by the
  coding agent.

Remote status is currently unconfirmed. The owner asked for deployment and
secret setup instructions, but did not yet report successful deploy/Cron/device
delivery in this chat.

Step 10b custom secrets, names only:

- `PUSH_CRON_SECRET`: owner-generated independent random value.
- `FIREBASE_SERVICE_ACCOUNT_JSON`: full server service-account JSON stored only
  in Supabase Edge Function Secrets.
- Supabase injects `SUPABASE_URL` and the legacy
  `SUPABASE_SERVICE_ROLE_KEY`; do not put them in Flutter.
- Vault stores the same Cron secret and the Function URL for pg_cron.

Deployment support files:

- `supabase/verification/step10b_cron_setup.sql`
- `supabase/verification/step10b_manual_checks.sql`
- `supabase/tests/step10b_notification_cleanup.test.sql`
- `docs/NOTIFICATIONS.md`

## Firebase client state before Step 10c

The owner has already run Firebase/FlutterFire setup after the original Step
10b implementation. Preserve these existing changes:

- `firebase_core: ^5.0.0` is present and locked to `5.0.0`.
- `lib/firebase_options.dart` exists.
- `android/app/google-services.json` exists for `com.medarkan.app`.
- Google Services Gradle plugin `4.4.4` is configured.
- `main.dart` calls `Firebase.initializeApp`.
- Android `applicationId` is `com.medarkan.app`.
- Android `namespace` and the Kotlin `MainActivity` package remain
  `com.example.medarkan`. This mismatch is not automatically a failure, but
  Step 10c must assess whether alignment is appropriate before changing it.

Firebase client configuration and `google-services.json` API identifiers are
not service-account secrets. The server service-account JSON must never enter
the Flutter app or repository.

## Awesome Notifications decision

The owner explicitly requested Awesome Notifications for displaying push
notifications. Earlier research on 2026-10-20 found
`awesome_notifications 0.12.1` and `awesome_notifications_fcm 0.12.1`, but the
new agent must re-check current pub.dev and repository facts before installing.

Important constraints:

- Use `awesome_notifications_fcm` for FCM integration if still required by its
  current official guide.
- Do not combine it with `firebase_messaging`, `flutter_local_notifications`,
  or another notification plugin. Awesome's documentation warns of resource
  conflicts and describes its FCM add-on as the replacement here.
- Verify the FCM add-on's license; pub.dev previously displayed it as unknown.
- The packages contain native Android code and notification permissions and
  must be tested on a real Android device in foreground, background and
  terminated states.
- The project minSdk 24 satisfied the previously documented minSdk 23
  requirement, but current requirements must be checked again.

## Step 10c required product result

Step 10c is Flutter/Android only:

- Initialize Awesome Notifications and channels `job_updates` and
  `account_updates` exactly once.
- Provide explicit localized notification-permission UX.
- Register the current FCM token with Supabase only while authenticated, on
  authenticated startup/login and token refresh.
- Unregister before Supabase sign-out while a valid session still exists.
- Never log, expose in state/routes/errors, or ordinarily persist an FCM token.
- Treat push payloads as untrusted; allowlist keys/statuses and validate UUIDs.
- Handle foreground, background and cold-start notification taps once, using
  validated existing routes and falling back to the inbox.
- Add a clean-architecture `notifications` feature with repository, use cases,
  Cubits and screens.
- Add an authenticated inbox route, Home unread badge, keyset pagination,
  refresh/load-more, mark one/all read, and preference toggles.
- Preserve the raw server `created_at` value for pagination.
- Support Arabic RTL and English, responsive 360x640 and 2.0 text scale, and
  loading/empty/offline/error states.
- Do not change database/Edge behavior during this step without reporting a
  proven compatibility issue and receiving separate approval.

Full acceptance criteria and tests are in `STEP10C_PROMPT.md`.

## Security issue requiring owner action

`supabase/verification/step6b_cron_setup.sql` still contained a value that
looked like a real `PURGE_CRON_SECRET` when Step 10b was reviewed. It must be
treated as compromised: rotate the remote secret and Vault copy, replace the
committed value with a placeholder, and clean Git history if that file was ever
committed. Do not reuse it as `PUSH_CRON_SECRET`.

## Out of scope for Step 10c

- iOS completion and Notification Service Extension.
- Rich images, action buttons, marketing topics/campaigns or schedules.
- Urgent nearby-pharmacist notifications.
- Crashlytics, Analytics, App Check and launch-readiness work.
- New database schema or Edge Function redesign.

## Context gaps and checks for the new chat

- Confirm whether migration `20261021000001` has been applied to dev.
- Confirm whether `send-push-notifications` has been deployed and Cron created.
- Confirm both Edge Function secrets exist without sharing their values.
- Confirm Firebase Cloud Messaging API is enabled and the service account has
  only the required messaging permission where practical.
- Confirm the old purge secret has been rotated and removed from the repo.
- No real Android push delivery result has been reported yet.
- Verify current package versions, compatibility, license and APIs before
  installing Awesome packages.
