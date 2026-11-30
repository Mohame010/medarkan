# Account Deletion

## Scope and policy

Step 11a implements the backend foundation for authenticated hard account
deletion. The selected policy is full erasure. Flutter UI, native FCM-token
cleanup, the external web deletion resource, Play Console declarations and
privacy-policy wording remain later work.

Full erasure intentionally removes applications connected to the deleting
account. When a pharmacy owner deletes their account, pharmacy and job cascades
also remove applications submitted by other users to those jobs. Notifications
whose `entity_id` points to an erased application are removed before the
cascade so another user is not left with a broken inbox item.

No legal retention duration is asserted. Verification audit rows belonging to
the deleting subject, and audit rows attributable to a deleting administrator,
are erased. A deleting reviewer's attribution on a credential held by another
user is replaced with the all-zero service actor so the other user's valid
credential is not destroyed.

## Authentication protocol

`delete-account` accepts only `POST` with an `application/json` body no larger
than 1 KiB:

```json
{"confirmation":"DELETE_MY_ACCOUNT"}
```

The confirmation prevents accidental calls but grants no authority. The body
accepts no user ID, phone, email, role or Storage prefix. The Function validates
the Bearer token with Supabase Auth and derives the target only from the
returned user. The validated JWT must contain a live `session_id` and an OTP
authentication timestamp no more than five minutes old. Refreshing an old
session is insufficient. Administrators must also have `aal2`.

The Function has `verify_jwt = false` deliberately. Authentication is enforced
inside the handler with `auth.getUser()`, followed by a database check of the
session. This avoids treating the gateway setting or an API key as proof of a
user identity. The service-role credential remains server-side and is never
logged or returned.

A private, cascading operation row provides a 30-second cross-instance lease
and limits starts to five per 15-minute window. It is not a background job or a
retained deletion receipt, and disappears when the Auth user is deleted.

## Deletion order

1. Validate method, body size, JSON shape and fixed confirmation.
2. Validate the access token with Auth and derive the user ID.
3. Verify the recent OTP, live session, rate limit and lease in Postgres.
4. List only objects under `<validated_user_id>/` in the private verification
   bucket through a service-only, keyset-paginated RPC.
5. Remove those names through the Storage API in chunks of at most 50.
6. Confirm the canonical prefix is empty.
7. Call `auth.admin.deleteUser(userId, false)`.
8. Return success only after hard Auth deletion succeeds.

No SQL function deletes `storage.objects` rows. An object outside the canonical
prefix is never deleted, even if its ownership metadata is unexpected. Such an
object can cause Auth deletion to fail and requires operator investigation.

## Database effects

The Auth deletion transaction performs the full-erasure preparation and then
existing cascades remove profiles, roles, practitioner details, pharmacies,
jobs, applications, subscriptions, verification requests and credentials,
notification preferences, device tokens, notifications and delivery state.

Reviewer and claimer foreign keys use `ON DELETE SET NULL`, and a row trigger
clears the matching claim timestamp. This lets an administrator delete their
account without blocking deletion or corrupting another user's request.

Phone, email, Auth identities, sessions, refresh capability and MFA data are
owned by Supabase Auth and are removed through hard Auth deletion. Their exact
provider-managed behavior must be confirmed with a disposable dev account
before Step 11b.

## Failure and retry behavior

- Authentication, confirmation and rate-limit failures change no data.
- Storage listing, removal, pagination and timeout failures leave the Auth user
  intact and are safely retryable after the short lease expires.
- Partial Storage cleanup is safely retryable because later calls list only
  objects that still exist.
- A database trigger or Auth deletion failure does not report success. The
  account remains, although verification files already removed cannot be
  restored.
- Duplicate calls are serialized by the database lease.
- If the success response is lost, the account is already gone and the token
  cannot authenticate a retry. Step 11b must interpret a subsequent missing
  Auth user as completion, clear local secure session data and delete the
  native FCM token.

## Residual JWT window

Hard deletion removes sessions and prevents refresh, but an already issued
stateless access JWT can remain cryptographically valid until expiry. The
deleted account loses all backing ownership, role, credential, profile and
admin rows, so sensitive existing mutations fail. Authenticated browsing of
non-personal marketplace or lookup data may continue until expiry.

The deletion endpoint always validates the live session. Disposable dev tests
must confirm a pre-deletion token cannot apply, publish, review, register a
device token, update notification preferences or read verification files after
deletion. Project JWT expiry should remain short enough for the accepted browse
window.

## Operations and rollback limitations

Deletion is irreversible at the application level. Storage objects, audit
history and cross-user applications removed under this policy cannot be
restored by the deletion workflow. Provider backups may retain historical data
according to Supabase's backup lifecycle; no duration is asserted here.

Apply the Step 11a migration before deploying the Function. Run the pgTAP and
Edge unit suites, then follow `supabase/verification/step11a_manual_checks.sql`
with disposable development accounts. Do not validate against production data.

## Remaining launch work

- Step 11b in-app deletion UI, fresh OTP flow, secure local-session clearing
  and native FCM-token deletion.
- Public external account-deletion resource.
- Privacy policy and Google Play Data Safety review.
- Disposable dev-project verification of Storage, Auth identities, sessions,
  MFA factors, stale JWT behavior and lost-response handling.

