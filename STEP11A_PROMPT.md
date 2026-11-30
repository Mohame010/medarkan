# Copy-paste prompt for Step 11a

```text
Follow ALL rules in `.agents/rules/` and the mandatory workflow in
`.agents/workflows/code-review.md`. Read the repository, relevant migrations,
`docs/DB_SCHEMA.md`, `docs/VERIFICATION.md`, `docs/NOTIFICATIONS.md`, and the
existing Edge Functions before responding. No emojis anywhere.

TASK
Step 11a only: design and, after explicit approval, implement the secure
backend account-deletion foundation for Med Arkan. This step is database plus
one authenticated Supabase Edge Function only. Do not build Flutter UI yet.

PROCESS (mandatory)
1. First reply with a detailed PLAN ONLY. Do not edit files, create migrations,
   add imports/dependencies, deploy functions, access remote Supabase, or delete
   any account/data until I explicitly approve the plan.
2. Before proposing deletion SQL, build a concrete deletion-impact inventory
   from the actual schema: every FK to `auth.users`, every cascade/restrict/set
   null path, every table containing user PII or user-owned business data,
   every audit reference, all Storage ownership/path behavior, Auth identities,
   sessions, MFA factors, device tokens, notifications, applications,
   subscriptions, pharmacies, jobs, verification requests and snapshots.
3. Separate verified facts, risks, and decisions requiring owner/legal input.
   Do not invent a retention obligation. If a retention decision is essential,
   present the smallest safe options and wait for my answer in the plan phase.
4. After approval, implement only the approved design. Docker is unavailable:
   write migrations/tests/manual checks but do not touch a remote project.

WHY THIS STEP EXISTS
- Google Play requires apps that create accounts to provide an in-app deletion
  path and an external web deletion-request resource. This Step 11a creates the
  backend only; Flutter UI is Step 11b and the public web resource/Play Console
  declaration is a later launch task.
- Supabase Auth user deletion requires server authority. Never expose a
  service-role/secret key to Flutter.
- Supabase documents that an Auth user cannot be deleted while owning Storage
  objects; verification files must therefore be removed through the Storage
  API before `auth.admin.deleteUser()`.
- Deleting `auth.users` revokes refresh capability and cascades sessions, but
  already-issued stateless access JWTs may remain valid until expiry. The plan
  must address that residual window for sensitive operations rather than
  pretending deletion instantly invalidates every JWT.

CURRENT PROJECT FACTS TO VERIFY IN THE REPO
- Auth is Supabase passwordless phone OTP, with email fallback for existing
  accounts. Phone/email live in `auth.users`, not `profiles`.
- Verification files are in the private bucket `pharmacist-verification` under
  `<user_id>/<upload_batch_id>/<slot>.jpg`. Delete files only through the
  Storage API, never by deleting `storage.objects` rows.
- Most user-owned rows use `on delete cascade`, including profiles, roles,
  practitioner details, pharmacies, jobs, applications, subscriptions,
  notifications, preferences and device tokens. Verify every claim against
  current migrations.
- Some reviewer/claim columns reference `auth.users` without `on delete set
  null`; these may block deletion for an account that acted as an admin.
  Known candidates include `verification_requests.claimed_by/reviewed_by` and
  pharmacy equivalents. Inventory all of them instead of fixing only the named
  examples.
- Audit `actor_id` columns may intentionally be plain UUIDs. Request audit rows
  may currently cascade through their request. Do not assume their retention
  semantics; report the actual behavior and ask for the policy decision.
- Step 10 notifications are complete in Flutter; device-token cleanup must not
  be relied on as the sole account deletion mechanism.
- Existing Edge Functions pin `npm:@supabase/supabase-js@2.117.2`. Reuse the
  established style unless the repository or current official API requires a
  justified change. A new external dependency requires approval.

REQUIRED PLAN CONTENT

A. Data-deletion matrix
- Table/resource, user linkage, personal/sensitive fields, current FK behavior,
  proposed delete/anonymize/retain result, execution owner (database cascade,
  Edge Function Storage API, or Auth Admin API), and retry consequence.
- Include indirect ownership. Example: owner deletion cascades pharmacy -> job
  -> applications, which also removes another user's application history.
  Flag every cross-user consequence explicitly; do not silently accept it.
- Include denormalized JSON snapshots such as applicant/job snapshots and any
  audit/subscription/payment-like records.

B. Retention decision
- Present at least these two explicit options if supported by the actual schema:
  1) full erasure of account-associated application and verification history;
  2) retain only legally/operationally necessary records after irreversible
     anonymization and removal of direct identifiers.
- Explain the minimum schema changes, privacy effect, referential effect and
  complexity of each. Do not claim Egyptian legal requirements without a
  cited legal decision from the owner or counsel.
- The implementation plan must identify which option it assumes and must not
  proceed until I choose it.

C. Authenticated deletion protocol
- Propose a `delete-account` Edge Function callable only by an authenticated
  user. Derive the target user ID exclusively from a server-validated access
  token; never accept a user ID, phone, email, Storage prefix or role from the
  request body.
- Use current Supabase authentication guidance. Do not rely only on
  `verify_jwt = true` without validating the user server-side. Do not log the
  Authorization header, user ID, phone, email, Storage paths or provider body.
- Propose a recent-authentication/reauthentication requirement appropriate for
  this passwordless OTP project. Specify how it will be proven server-side,
  its freshness window, replay behavior and rate limiting. Do not assume the
  client saying “OTP verified” is proof. If current Supabase APIs cannot prove
  this cleanly, stop and present alternatives.
- Require an explicit fixed confirmation value in the request solely to
  prevent accidental calls; it is not authorization.
- Only POST; bounded request body; stable non-sensitive errors; generic
  counts/status response; no CORS broadening beyond actual Flutter needs.

D. Safe deletion order and failure semantics
- Delete or fully purge every object under the authenticated user's canonical
  Storage prefix through the Storage API using bounded pagination/chunks.
- Never delete another user's prefix, even if request data is malicious.
- Do not delete the Auth user until Storage removal is confirmed complete,
  because Supabase blocks deleting a Storage object owner and a deleted caller
  cannot retry an authenticated cleanup.
- Apply the approved database FK/anonymization preparation, then call
  `auth.admin.deleteUser(userId, false)` server-side.
- Design for partial failure, timeout, duplicate invocation and a lost success
  response. State exactly which failures are safely retryable and whether an
  operation record is necessary today. Avoid a job system unless the real
  failure model proves it is needed.
- Remove current notification/device-token data as part of database deletion;
  Step 11b may additionally delete the native FCM token after server success.
- Do not report success until Auth deletion succeeds. Return no deleted PII.

E. Database changes
- New migration(s) only; never edit applied migrations.
- Resolve every FK that can block an owner/admin deleting their own account.
  Prefer `on delete set null` for nullable reviewer/claimer references when the
  referenced business record remains, but justify each FK individually.
- Preserve all existing RLS/grant discipline. Any new table must have RLS,
  revokes and least privilege in the same migration. Avoid a new table unless
  needed for correctness/idempotency.
- Any SECURITY DEFINER logic belongs in `private`, has `set search_path = ''`,
  explicit qualification and minimal grants. The client must never receive a
  service-role deletion RPC.
- If sensitive operations need live-session validation during the residual JWT
  window, propose a narrowly scoped reusable server check and identify which
  existing operations need it; do not expand implementation outside Step 11a
  without separate approval.

F. Edge Function implementation after approval
- Put privileged orchestration in `supabase/functions/delete-account/` with
  small testable modules and bounded network/storage work.
- Reuse the installed pinned `supabase-js` import if compatible; do not add a
  new auth framework silently.
- `SUPABASE_URL` and server secret/service-role credentials are injected by
  Supabase and never committed or returned.
- Add the function configuration deliberately. Explain whether `verify_jwt`
  is true/false under the current Supabase key model and how authorization is
  still enforced in the handler.
- Do not deploy or call it remotely.

TESTS
- pgTAP/schema tests proving authenticated/anon cannot call privileged cleanup,
  all blocking FKs have the approved behavior, other users' rows remain, and
  cascades/anonymization match the selected retention policy.
- Edge unit tests for method, missing/invalid/expired token, user-ID spoofing,
  missing confirmation, stale recent-auth proof, body size, Storage pagination,
  chunk failure, object prefix isolation, Auth delete failure, success, retry
  after partial Storage cleanup, and sanitized logs/responses.
- Test accounts with every role, multiple roles, pharmacy ownership, jobs,
  applications both as applicant and owner, subscriptions, notifications,
  verification records/files, and admin reviewer/claimer references.
- A cross-user regression test must prove deleting a pharmacy owner does not
  accidentally expose or corrupt another user's remaining data. If current
  cascades intentionally delete cross-user application history, make that an
  explicit approval item and test it.
- Add `supabase/verification/step11a_manual_checks.sql` with pre/post queries
  that use disposable dev IDs/placeholders and never contain real PII/secrets.
- Provide a manual Storage/Auth verification checklist, but do not execute it
  remotely.

DOCUMENTATION
- Add `docs/ACCOUNT_DELETION.md` documenting the selected policy, deletion
  order, retained/anonymized categories, retry behavior, residual JWT window,
  operational checks and rollback limitations.
- Update `docs/DB_SCHEMA.md` only where the implemented schema changes it.
- Record that deletion is irreversible and backups may retain data according
  to the provider's backup lifecycle; do not invent a duration.
- Record remaining launch work: Step 11b in-app UI and native cleanup, external
  web deletion path, privacy-policy/Data Safety disclosure, and real dev tests.

OUT OF SCOPE
- No Flutter UI or client deletion call in Step 11a.
- No public deletion website, Play Console submission or privacy-policy legal
  wording yet.
- No report/block system, Crashlytics, Analytics, App Check/CAPTCHA, billing,
  production project, backup automation or unrelated schema refactor.
- No soft-delete-only implementation: merely marking an app row deleted does
  not satisfy removing account access.
- No client-side service-role key and no direct client deletion of
  `auth.users` or Storage metadata.

DONE CRITERIA AFTER APPROVAL
- Selected retention behavior is explicit and tested.
- Storage is removed through the Storage API before hard Auth deletion.
- Target identity comes only from a validated authenticated user.
- Blocking FKs and cross-user cascade effects are handled deliberately.
- No secrets or sensitive logs; retries are bounded and documented.
- Run available Edge tests/static checks and the repository code-review
  workflow. Report exactly what ran and what could not run because Docker or
  remote access is unavailable.
- Final response lists files, decisions, test output, unresolved legal/remote
  checks, migration apply order, Function deploy command, and the exact manual
  dev validation required before starting Step 11b.
```
