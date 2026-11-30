# Copy-paste prompt for Step 10c

```text
Follow ALL rules in `.agents/rules/` and the mandatory workflow in
`.agents/workflows/code-review.md`. Read `STEP10C_HANDOFF_README.md` and
`docs/NOTIFICATIONS.md` fully before responding. No emojis anywhere.

TASK
Implement Step 10c only: Android-first Flutter notification integration using
Awesome Notifications, including FCM token lifecycle, the authenticated inbox,
notification preferences, unread count, and safe notification-tap routing.

PROCESS (mandatory)
1. First inspect the real repository and reply with a detailed PLAN ONLY. Do
   not edit files, install packages, or run FlutterFire until I explicitly
   approve the plan.
2. The first response must also include the dependency proposal required by
   `.agents/rules/00-core.md` for every new direct package. Verify current
   pub.dev/repository facts; do not reuse stale version numbers blindly.
3. After my approval, install approved packages with `flutter pub add`; never
   hand-edit package versions. Then implement, test, and run the required code
   review workflow.

CURRENT VERIFIED REPOSITORY FACTS
- Flutter 3.35.1 / Dart 3.9.0, Android first, minSdk 24.
- Clean architecture is presentation -> domain -> data. Cubits depend only on
  use cases. Data access belongs in data. Shared logic used twice belongs in
  `lib/core/`.
- Firebase Core is already configured by the owner:
  `firebase_core: ^5.0.0`, `lib/firebase_options.dart`,
  `android/app/google-services.json`, and the Google Services Gradle plugin
  exist. `main.dart` already calls `Firebase.initializeApp`.
- Final Android `applicationId` is currently `com.medarkan.app`.
  `namespace` and `MainActivity` still use `com.example.medarkan`; assess this
  mismatch in the plan and change it only if technically justified.
- Do not expose or copy any Firebase service-account JSON into Flutter. The
  Firebase client config files are not the server service-account secret.
- Step 10a database migrations and RPC contracts exist in
  `supabase/migrations/20261020000002_notification_tables.sql` through
  `20261020000006_notification_events.sql`.
- Step 10b sender exists at
  `supabase/functions/send-push-notifications/`. It sends FCM HTTP v1 data in
  Awesome Notifications' stringified `content` format with channel keys
  `job_updates` and `account_updates`.
- Step 10b remote deployment and real-device delivery are not confirmed. Do
  not claim they are working without evidence.

DEPENDENCY DECISION
- The owner explicitly wants `awesome_notifications` for display.
- Evaluate and propose only the direct Awesome packages actually required by
  the current official integration guide, including
  `awesome_notifications_fcm` if required for remote FCM.
- Do not add `firebase_messaging`, `flutter_local_notifications`, or another
  notification plugin. Awesome's documentation warns these overlap/conflict,
  and `awesome_notifications_fcm` replaces `firebase_messaging` here.
- `firebase_core` already exists; do not add or upgrade it without showing a
  concrete compatibility need.
- Include publisher, latest stable version/date, points/likes, license,
  Android support, native requirements, transitive dependencies, open issues,
  maintenance status, app-size/privacy/permission risks, alternatives, and a
  compatibility check against this repo. Flag any unknown license instead of
  guessing.

REQUIRED DESIGN
A. Native/bootstrap integration
- Android first only. Preserve Firebase configuration already created by the
  owner. Do not run an interactive external Firebase command silently.
- Initialize Awesome Notifications exactly once after Firebase and before the
  app depends on notification callbacks.
- Define channels whose keys exactly match Step 10b:
  `job_updates` and `account_updates`. Use appropriate importance without
  full-screen intents or unnecessary permissions.
- Request Android notification permission through explicit, localized UX; do
  not surprise the user at cold start. Handle denied and permanently denied
  states and allow retry/open-settings where supported.
- Background/static callbacks must follow the installed package's current API,
  use `@pragma('vm:entry-point')` where required, and must not depend on a
  `BuildContext` or assume the main isolate is available.

B. Token lifecycle and account isolation
- Use the Step 10a RPCs `register_device_token(p_token, p_platform)` and
  `unregister_device_token(p_token)`. Platform is `android`.
- Register only when an authenticated Supabase user exists. Register on login,
  authenticated startup, and FCM token refresh.
- Unregister the current token before sign-out while the authenticated session
  still exists. Inspect the existing Auth/Home sign-out flow and place this at
  the correct architectural boundary without coupling presentation to data.
- Never log, expose in state, route, analytics, error text, or persist the FCM
  token in ordinary storage. If background delivery requires cross-isolate
  coordination, design the smallest safe mechanism and justify it.
- Token registration failure must not sign the user out or block app startup;
  expose a retryable non-sensitive state where appropriate.

C. Notification data boundary and navigation
- Treat every remote payload as untrusted. Allowlist event types and keys,
  validate UUIDs and status codes, and reject malformed or unknown payloads.
- Supported events:
  `new_application`, `application_status_changed`,
  `practitioner_verification_decided`, and
  `pharmacy_verification_decided`.
- Payload fields may include only `notification_id`, `event_type`, `entity_id`,
  `job_id`, `pharmacy_id`, and allowed status codes. Never trust a payload for
  authorization or display sensitive server data.
- Notification taps route only through validated IDs to an existing safe
  destination. If a precise destination is not available for an event, route
  to the inbox rather than inventing a route or bypassing guards.
- Handle cold-start, background, and foreground taps without duplicate
  navigation. Reuse the router's root navigator key or another existing safe
  mechanism; never retain `BuildContext` in a singleton.

D. Notification feature architecture
- Create `lib/features/notifications/{data,domain,presentation}` using the
  existing repository/use-case/Cubit patterns. Use hand-written immutable
  models; no code generation.
- Data contracts must match these existing RPCs exactly:
  `register_device_token`, `unregister_device_token`,
  `get_my_notification_preferences`,
  `update_my_notification_preferences`,
  `list_my_notifications`, `get_my_unread_notification_count`,
  `mark_notification_read`, and `mark_all_notifications_read`.
- Read the actual migrations before deciding parameter/return field names.
- Map only known database error codes. Hide unknown server text and never use
  `select('*')`.
- Inbox pagination must preserve the raw server `created_at` string for its
  `(created_at, id)` keyset cursor. Guard concurrent load-more and de-duplicate
  by notification ID.

E. UI and state
- Add an authenticated notifications route and an entry point on Home with an
  unread badge. Do not place sensitive notification text in route arguments.
- Inbox: loading skeleton, empty, offline, error/retry, pull-to-refresh,
  newest-first lazy list, guarded load-more, mark one read, and mark all read.
- Preferences: master push toggle and the three existing categories. The inbox
  remains available when push is disabled.
- Use localized ARB strings for Arabic and English, RTL-safe directional
  layout, existing theme/spacing/widgets, 48dp touch targets, and no hardcoded
  display text in Dart.
- Avoid whole-screen rebuilds for an unread-count change. Dispose all streams,
  listeners, ports, and subscriptions.

TESTS
- Data contract tests for exact RPC names/parameters and safe error mapping.
- Payload parser tests for every supported event plus malformed UUID, unknown
  event, unknown key, invalid status, missing key, and sensitive extra data.
- Token lifecycle tests: authenticated startup/login, refresh, logout ordering,
  unauthenticated callback, registration failure, and no token leakage.
- Cubit tests for inbox first page, raw cursor pagination, de-duplication,
  concurrent load-more guard, refresh, mark one/all, preferences, offline and
  unknown errors.
- Router/tap tests for foreground, background, cold start, invalid payload,
  duplicate action, and fallback-to-inbox behavior.
- Widget tests at 360x640 for Arabic RTL and English LTR, text scale 2.0, empty,
  loading, error, long text, preferences, unread badge, and keyboard/safe-area
  behavior where relevant.
- Regression tests for auth sign-out, app startup, Home, and existing routes.
- After implementation run `flutter analyze`, relevant tests, then the full
  Flutter suite if practical. Build a debug APK if the environment permits.

OUT OF SCOPE
- No new database schema or Edge Function behavior unless a proven Step 10b
  compatibility bug is found; report it and request approval separately.
- No iOS completion, rich images, action buttons, topics, marketing campaigns,
  analytics, Crashlytics, notification scheduling, or urgent nearby alerts.
- No `firebase_messaging`, `flutter_local_notifications`, full-screen intents,
  background location, or silent authorization bypass.

DONE CRITERIA
- Update `docs/NOTIFICATIONS.md` with initialization, channels, token lifecycle,
  permission UX, routing, real-device checks, and known platform limitations.
- No secrets or sensitive logs. No unapproved dependency. No unrelated refactor.
- Run the repo self-verification checklist and
  `.agents/workflows/code-review.md`. Report exact commands/results and anything
  not executable. Do not claim real FCM delivery without a real Android test.
- Final response must list changed files, package versions selected by the
  solver, architectural decisions, automated results, manual Android test
  steps, and any blocker before Step 10 is considered complete.
```
