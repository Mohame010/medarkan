# Practitioner Identity Verification

This document describes Step 5a, which collects evidence for pharmacists and interns. It does not make an approval decision. Step 6 owns approval, rejection, resubmission decisions, exposure of `reason_code`, and deletion of verification files.

## Roles and documents

- A pharmacist may submit `syndicate_card` only.
- An intern may submit `intern_card` or `enrollment_certificate`.
- Pharmacists provide a normalized registration number, active syndicate branch, and expiry date.
- Interns provide an expiry year. The database stores it as December 31 of that year.
- Date-only validation uses the current calendar date in `Africa/Cairo`. Challenge expiration uses `now()`.

## Request lifecycle

The request states are:

```text
draft -> pending -> approved
                    rejected
                    needs_resubmission -> draft
```

There is at most one open request per user. A rejected request is historical and does not block a new request.

`start_verification` behavior:

- A new request creates a draft, challenge, and upload batch.
- An unexpired draft resumes with the same challenge, batch, and expiry. This does not consume an attempt.
- An expired draft generates a new challenge and batch.
- `p_renew = true` generates a new challenge and batch.
- `needs_resubmission` generates a new challenge and batch and moves back to draft.
- `pending` raises `request_pending`.
- A verified profile raises `already_verified`.

The limit is five actual challenge generations in one fixed 24-hour window beginning at the first generation. Resumes do not count. The sixth generation is rejected with `too_many_attempts`. The window is reset only after its 24 hours have elapsed.

Abandoned drafts and their Storage files are cleaned up in Step 6.

## Files and Storage

The private bucket is `pharmacist-verification`. Files are JPEG only, maximum 3 MB, with paths:

```text
<user_id>/<upload_batch_id>/<slot>.jpg
```

Allowed slots are `card-front.jpg`, `card-back.jpg`, `selfie.jpg`, and `certificate.jpg`. The required slots are:

- `syndicate_card`: card-front, card-back, selfie
- `intern_card`: card-front, card-back, selfie
- `enrollment_certificate`: certificate, selfie

Clients have INSERT access only, through a private security-definer helper. The helper checks the authenticated user, draft status, matching batch, unexpired challenge, exact path, and document-specific slot. Clients cannot update or delete objects. Retaking an already-uploaded slot renews the batch; it does not overwrite the old path.

There is initially no client SELECT policy. Supabase documentation states that ordinary new uploads need INSERT, while upsert requires SELECT, INSERT, and UPDATE. The app must therefore upload with `upsert: false`. A duplicate response for the exact expected path is treated as that slot already being uploaded; `submit_verification` remains the final authority and checks object existence and JPEG metadata.

If the API test below demonstrates that the current Storage API requires SELECT for a new upload response, apply only the commented narrow SELECT policy in `supabase/verification/step5a_manual_checks.sql`. It uses the same helper and grants no general bucket or object read access.

## Manual Storage API test

Run this with a disposable development user and a tiny valid JPEG. Do not use a production user or real identity document. Obtain a development access token for the disposable user and use a request whose status is `draft`, whose challenge is unexpired, and whose batch is current.

Test 1: new upload to the user’s own exact path.

```bash
curl -i -X POST "https://YOUR_PROJECT.supabase.co/storage/v1/object/pharmacist-verification/USER_UUID/BATCH_UUID/selfie.jpg" \
  -H "Authorization: Bearer DEV_ACCESS_TOKEN" \
  -H "apikey: DEV_ANON_KEY" \
  -H "Content-Type: image/jpeg" \
  --data-binary "@tiny.jpg"
```

Expected: the upload succeeds. If it fails because the Storage API requires SELECT for its response, apply the narrow fallback policy and repeat.

Test 2: duplicate upload to the same exact path with `upsert` disabled.

Repeat the same request without an upsert header.

Expected: Storage reports that the object already exists. The app treats that exact-path duplicate as the slot already being uploaded. It does not use `upsert=true`.

Test 3: upload to another user’s folder.

Change only the first path segment to another disposable user’s UUID.

Expected: the upload is denied by the Storage policy.

Test 4: replace an already-uploaded slot.

Call `start_verification(..., p_renew = true)` and use the returned new batch ID. Upload the replacement into the new batch path and upload all other required slots again.

Expected: the new batch is accepted; the old batch remains unavailable to the client and is handled by Step 6 cleanup.

## Submission

`submit_verification` requires every slot for the document type, an unexpired challenge, and JPEG metadata when metadata is present. It then atomically sets the request to `pending`, snapshots `profiles.full_name` into `submitted_full_name`, and sets `profiles.verification_status` to `pending`.

Step 5a did not grant client access to reviewer fields. Step 6a grants access
to `reason_code` on the caller's own rows, but never to `reviewer_message`.

## Step 6a admin review

An account becomes a verification admin only after its UUID is inserted into
`public.admin_users` by the project owner in the development or production SQL
Editor. Example to adapt and run manually: `insert into public.admin_users
(user_id) values ('YOUR_ADMIN_USER_UUID');`. Never seed an admin in a migration.
`get_my_admin_status()` reports membership separately from the JWT `aal2` claim,
so an admin at `aal1` can be sent to MFA. Every other admin RPC requires both.

The queue shows pending requests oldest first, with a maximum page size of 50.
The cursor is `(submitted_at, id)`. Duplicate claims count only other users'
pending or approved requests with the same normalized pharmacist number and
branch. `number_already_verified` checks another user's current credential.
Queue results contain no phone, email, or user ID. A successful claim returns
the evidence identifiers needed for review. A claim lasts 20 minutes; another
admin can take an expired lease. Claim and decision reject self-review with
`cannot_review_own`. All mutation RPCs lock the profile row before the request
row, then recheck request state and lease under the request lock. This matches
`start_verification` and `submit_verification` and avoids inverted lock order.

An admin with a valid claim can approve, reject, or request resubmission.
Approval records a verified credential and changes the profile to `verified`.
Rejection changes it to `rejected`. Resubmission changes it to `unverified` so
the badge invites another attempt and the full-name lock is released; the next
`start_verification` reuses that request row with a new batch. Reviewers supply
only a reason code for rejection or resubmission: `name_mismatch`,
`number_mismatch`, `photo_mismatch`, `code_invalid`, `document_unreadable`,
`document_suspicious`, `document_expired`, or `other`. Approval has no reason.
The app must show `reason_code` only while the request status is `rejected` or
`needs_resubmission`. `reviewer_message` remains unused and unreadable.
There is no approval-revocation RPC yet; it is deferred.

Admin Storage reads are limited to a pending request claimed by that admin
with an active lease and an exact matching user/batch file path. The optional
Step 5a own-draft SELECT fallback may or may not have been applied on a given
project; inspect `pg_policies` before deployment. If present, it grants only
the requesting user's own current draft reads. Admins do not receive files
through signed URLs; instead, the implemented mechanism is a Storage SELECT
policy (`private.can_admin_read_verification_file`) limited to files of a
pending request claimed by that admin, downloaded directly with the Storage
client.

The service process lists purgeable object names from the private bucket,
deletes those objects through the Storage API, and then calls
`mark_verification_files_purged(p_limit integer default 100)`. Each call
processes at most the clamped limit of 1..500 eligible requests in
`(user_id, id)` order, keeping lock duration bounded. Reused request rows are
marked again after a new decision when `files_deleted_at < reviewed_at`.
The keep set is pending batches and draft
batches whose challenge expired less than one hour ago. Closed requests,
older expired drafts, superseded batches, and malformed paths are purgeable.
Only closed requests get `files_deleted_at`, and only after their exact
`<user_id>/<batch_id>/` prefix has no objects. Drafts are never marked.
Neither SQL function deletes a Storage row. Step 6b supplies the scheduled
service workflow below.
The listing query compares objects against requests and is
O(objects x requests); that cost is acceptable at the MVP's expected volume.

Step 11a supersedes the earlier audit-retention assumption for account
deletion. Under the approved full-erasure policy, audit rows for the deleting
subject's requests and rows attributable to a deleting administrator are
removed in the Auth deletion transaction. No legal retention duration is
asserted without a separate owner or counsel decision.
The audit trigger intentionally allows the table owner to update or delete
rows for controlled maintenance while rejecting non-owner changes.

## Step 6b file purge operation

The `purge-verification-files` Edge Function accepts POST with an
`x-purge-secret` header. The secret permits only a cleanup trigger: its
response contains counts, with no object names or account identifiers.
`verify_jwt = false` is intentional because the scheduled caller has no user
JWT. The function checks the shared secret before creating its privileged
client. The service-role client calls only the Step 6a listing and marking
RPCs and Storage `remove()`. Only names returned by the listing RPC are sent
to Storage. The SQL keep set protects pending requests and fresh drafts.

The function lists up to 100 names per pass, deletes in chunks of 50, and
retries a failed chunk one object at a time. It remembers failed names for
this invocation and skips them if listed again. A page with no deletions ends
the listing loop; there are also five-pass and 25-second work bounds. A
successful `remove()` call counts only names in its returned deleted-file
array. Missing names are counted as failed, even when the call reports no
error. Marking then calls the bounded Step 6a RPC until it returns fewer than
100, or reaches its own five-pass or time bound. Repeated and overlapping
runs are safe because the SQL listing remains authoritative and marking is
idempotent. The cron interval is ten minutes, much longer than the function's
25-second work budget.
The [Storage `remove()` reference](https://supabase.com/docs/reference/javascript/file-buckets-remove)
defines its result as an array of deleted file objects, which is why a name
absent from that array is not counted as deleted. The exact `npm:` import pins
`supabase-js` 2.117.2, released September 25, 2026, the newest stable release
older than 14 days when this implementation was prepared; see its
[releases page](https://github.com/supabase/supabase-js/releases).

There is a Step 6a pagination limit: the listing RPC has no cursor or
failed-name exclusion parameter. If the first 100 names all fail permanently,
later names can remain out of reach. Individual retry keeps one failure from
blocking other names on that page, but a complete fix for an all-failing page
would need a separately approved SQL pagination or exclusion change. Do not
delete `storage.objects` rows directly.

### Dev setup

1. Generate a new secret from at least 32 random bytes, for example
   `openssl rand -hex 32`. Keep it in a password manager, never commit it, and
   avoid placing the value in shell history. Use your shell's no-history input
   or a protected temporary environment file when supplying it to the CLI.
2. Set the function secret in the dev project with
   `supabase secrets set PURGE_CRON_SECRET=YOUR_RANDOM_SECRET --project-ref YOUR_DEV_PROJECT_REF`.
   Replace the placeholder only in your local command. Supabase already injects
   `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` into hosted Edge Functions;
   do not set or commit a service-role key. The latter variable is the legacy
   key. Supabase also injects newer `SUPABASE_SECRET_KEYS` JSON, but this
   function currently uses the legacy key with `supabase-js`; plan a separate
   migration before the legacy key is retired. See the [function environment
   reference](https://supabase.com/docs/guides/functions/secrets) and [API key
   migration guide](https://supabase.com/docs/guides/getting-started/migrating-to-new-api-keys).
3. Deploy to dev with
   `supabase functions deploy purge-verification-files --project-ref YOUR_DEV_PROJECT_REF --use-api`.
   The `--use-api` flag bundles remotely and does not require Docker. Verify
   the function-specific `verify_jwt = false` setting from `supabase/config.toml`
   is in the deployed configuration. See the [CLI deploy reference](https://supabase.com/docs/reference/cli/supabase-functions-deploy).
4. In your local copy of `supabase/verification/step6b_cron_setup.sql`, replace
   the full function URL and secret placeholders, then run that SQL once in the
   dev SQL Editor. Do not save or commit the filled copy. It enables `pg_cron`,
   `pg_net`, and Vault if needed; stores the URL and secret in Vault; and
   schedules `purge-verification-files-dev` every ten minutes. The
   `net.http_post` timeout is 35 seconds, allowing the 25-second work budget
   plus network overhead. The [schedule guide](https://supabase.com/docs/guides/functions/schedule-functions)
   shows the Vault, cron, and pg_net pattern.
5. Invoke once manually with `curl` using POST and the same secret. Supply
   the header value from a protected local variable so the secret is absent
   from shell history:

   ```bash
   curl -i -X POST 'https://YOUR_DEV_PROJECT.supabase.co/functions/v1/purge-verification-files' \
     -H "x-purge-secret: ${PURGE_CRON_SECRET}" \
     -H 'Content-Type: application/json' -d '{}'
   ```

   Set `PURGE_CRON_SECRET` in your shell using a no-history method before this
   command. The response contains only `listed`, `deleted`, `failed`,
   `marked`, `iterations`, and `stoppedBecause`.

### Manual verification and operations

- Confirm the `pharmacist-verification` bucket's object count decreases after
  eligible old files exist. Confirm closed requests gain `files_deleted_at`
  only once their exact user/batch prefix has no objects.
- Confirm a pending request's files and a fresh draft's files remain. Use
  disposable development accounts and files. Confirm an invocation without
  `x-purge-secret` returns HTTP 401 with only count fields; a wrong secret has
  the same response.
- Inspect recent cron executions with
  `select * from cron.job_run_details where jobid = (select jobid from cron.job where jobname = 'purge-verification-files-dev') order by start_time desc limit 20;`.
  Inspect HTTP status and response counts with
  `select id, status_code, content, timed_out, error_msg, created from net._http_response order by created desc limit 20;`.
  pg_net keeps responses for six hours by default; cleanup may occur later
  when its worker runs. See the [pg_net guide](https://supabase.com/docs/guides/database/extensions/pg_net).
- Unschedule with `select cron.unschedule('purge-verification-files-dev');`.
  To rotate, first unschedule, generate a new random secret, and update the
  function secret. In the SQL Editor, run
  `select vault.update_secret((select id from vault.decrypted_secrets where name = 'verification_purge_cron_secret_dev'), 'NEW_RANDOM_SECRET');`
  with the real value supplied only there. Do not commit the edited SQL.
  Test a manual POST with the new value, then rerun only the `cron.schedule`
  statement from `step6b_cron_setup.sql`. The [Vault guide](https://supabase.com/docs/guides/database/vault)
  documents `vault.update_secret`.

Vault encrypts the secret at rest, but pg_net writes the decrypted header to
its request queue. Anyone with direct database access can read the queued
header. Direct database access is currently limited to the project owner;
rotate the secret if that changes. See [Supabase's pg_net header warning](https://supabase.com/docs/guides/troubleshooting/database-roles-can-read-request-headers-queued-by-pg_net-ad6357).

## Step 7a pharmacy verification

### Overview and multi-role rules

Each pharmacy has its own verification state and request history. A user may
hold more than one role (for example, both `pharmacist` and `pharmacy_owner`)
and may own more than one pharmacy establishment. Pharmacy RPCs check for
membership in `user_roles(role = 'pharmacy_owner')` without assuming it is the
user's sole role. An owner can register up to 10 pharmacies; attempting to add
an 11th raises `too_many_pharmacies`.

To prevent accidental duplicates by the same owner, a unique index on
`public.pharmacies(owner_id, license_number, governorate_id)` enforces
uniqueness per owner; collisions raise `duplicate_pharmacy`. To prevent
different owners from verifying the same physical pharmacy license, the
partial unique index `(license_number, governorate_id) where status = 'verified'`
is evaluated on approval; collisions raise `license_taken`.

### Request lifecycle and state machine

A pharmacy has at most one open verification request, enforced by the partial
unique index `uq_pharmacy_verification_requests_one_open` on `(pharmacy_id)`
where status is in `('draft', 'pending', 'needs_resubmission')`.

The request state machine progresses as follows:

```text
draft -> pending -> approved
                 -> rejected
                 -> needs_resubmission -> draft
```

Pharmacy status and profile status interact with request states:
- Adding a pharmacy (`add_pharmacy`): pharmacy status begins as `unverified`.
- Updating pharmacy details (`update_pharmacy_details`): allowed only when
  pharmacy status is `unverified` or `rejected` and no pending request exists.
  If status was `rejected`, it resets to `unverified`.
- Starting verification (`start_pharmacy_verification`): creates or resumes a
  `draft` request with an unexpired 6-character challenge code and upload batch.
  An unexpired draft returns the existing challenge and batch without consuming
  a rate-limit attempt. An expired draft, a request in `needs_resubmission`, or
  calling with `p_renew = true` issues a new challenge code and batch ID.
  Rate limit is 5 actual challenge generations per fixed 24-hour window, shared
  at the profile level across all owned pharmacies and practitioner requests;
  exceeding this raises `too_many_attempts`.
- Submitting verification (`submit_pharmacy_verification`): moves request to
  `pending`, snapshots pharmacy profile fields into `submitted_data`, moves
  the pharmacy status to `pending`, and sets `profiles.verification_status` to
  `pending` if currently `unverified` or `rejected`.
- Admin decision (`admin_decide_pharmacy_verification`):
  - `approve`: request status becomes `approved`. Pharmacy status becomes
    `verified` (checks verified license unique index; raises `license_taken` on
    conflict). Profile `verification_status` becomes `verified`.
  - `reject`: request status becomes `rejected` with a mandatory reason code.
    Pharmacy status becomes `rejected`. Profile `verification_status` becomes
    `rejected` only if profile is not already `verified` and no other pending
    pharmacy or practitioner requests exist for that user.
  - `needs_resubmission`: request status becomes `needs_resubmission` with a
    mandatory reason code. Pharmacy status becomes `unverified`. Profile
    `verification_status` becomes `unverified` only if profile is not already
    `verified` and no other pending pharmacy or practitioner requests exist.
    The owner can resume via `start_pharmacy_verification`, which reuses the
    same request row, resets status to `draft`, and issues a fresh batch and
    challenge code.

Profile verification status is a summarized display badge for the account. It
is not an authorization signal for a pharmacy. Step 8 job publishing must
authorize against `pharmacies.status = 'verified'` for the specific pharmacy
publishing the job, never `profiles.verification_status`.

Step 8a implements that rule in the private job RPCs. The specific pharmacy is
locked and revalidated before publication or reopening. It must also have a
location. The location itself is not reviewed by an administrator today.
Before launch, pharmacy review must show the submitted location to admins, and
an admin-only correction RPC must be added for a verified pharmacy whose
location is locked. These review and correction features are documented debt,
not part of Step 8a.

### Document slots and applicant relations

Evidence files are uploaded to the private bucket `pharmacist-verification`
under `<user_id>/<upload_batch_id>/<slot>.jpg` (JPEG format, maximum 3 MB).

Applicant relations and required slots:
- `license_holder`: `id-front.jpg`, `id-back.jpg`, `license.jpg`, `facade.jpg`.
- `manager`: `id-front.jpg`, `id-back.jpg`, `license.jpg`, `facade.jpg`.
- `lessee_partner`: `id-front.jpg`, `id-back.jpg`, `license.jpg`, `facade.jpg`,
  and additionally `authorization.jpg`.

Applicant identity document types may be `syndicate_card` or `national_id`.
Applicant full name must pass `private.validate_personal_name` (3+ words,
5..150 characters, letters only). Pharmacy and practitioner slots are strictly
segregated; practitioner upload paths cannot be used for pharmacy verification
batches.

### Storage security and admin download

Clients have INSERT-only access through `private.can_upload_verification_file`,
which verifies caller identity (`auth.uid()`), active draft status, matching
upload batch ID, unexpired challenge, and document-compatible slots.

Admins do not receive files through signed URLs. Instead, the database grants
authenticated admins SELECT on `storage.objects` governed by the RLS policy
`verification_objects_select_claimed_admin`, which executes
`private.can_admin_read_verification_file`. The helper permits reading files
only when:
1. Caller is an active verification admin with AAL2 MFA (`private.is_verification_admin()`).
2. The object belongs to the `pharmacist-verification` bucket and follows the
   canonical path `<user_id>/<upload_batch_id>/<slot>.jpg`.
3. An active claim lease (< 20 minutes) exists on a pending request matching
   that user ID and upload batch ID, belonging to the calling admin.

Admin clients download evidence files directly through the Supabase Storage
client (`supabase.storage.from('pharmacist-verification').download(path)`).

### Storage purge and Edge Function compatibility

The service-role cleanup process operates across both practitioner and pharmacy
verification files:
- `private.list_purgeable_verification_files(p_limit integer default 100)`:
  returns object names outside the active keep sets. The keep sets protect:
  1. Pending practitioner requests and practitioner drafts expiring within 1 hour.
  2. Pending pharmacy requests and pharmacy drafts expiring within 1 hour.
- `private.mark_verification_files_purged(p_limit integer default 100)`:
  identifies closed requests (`approved`, `rejected`, `needs_resubmission`) whose
  Storage objects under `<user_id>/<upload_batch_id>/` have been completely
  removed. Candidates from practitioner and pharmacy requests are fairly
  interleaved using `row_number() over (order by coalesce(reviewed_at, created_at), user_id, id)`
  so both request types receive capacity without starvation. Marking acquires
  locks in the order `profile`, then `request` (intentionally omitting the
  pharmacy lock to avoid unnecessary contention), records `files_deleted_at = now()`,
  and writes an audit row with actor `'00000000-0000-0000-0000-000000000000'`
  and action `'files_purged'` to the corresponding audit table.

The scheduled Edge Function `purge-verification-files` requires zero code
changes because:
1. It is bucket-centric, operating entirely on the `pharmacist-verification` bucket.
2. It calls the existing RPC signatures `list_purgeable_verification_files` and
   `mark_verification_files_purged` with `p_limit`.
3. The SQL layer encapsulates all schema differences, document slot rules,
   keep-set definitions, interleaving, and audit logging.

### Pharmacy reason codes

Rejection and resubmission decisions require exactly one reason code from the
following eight options. Approvals must not include a reason code.

| Reason Code | Trigger Condition / Description | Source |
|---|---|---|
| `applicant_mismatch` | Applicant identity, name, or relation does not match the commercial register or syndicate records | `admin_decide_pharmacy_verification` |
| `license_mismatch` | Pharmacy license details (number, address, manager, or owner) do not match submitted records | `admin_decide_pharmacy_verification` |
| `facade_mismatch` | Exterior pharmacy facade photograph does not match registered name or address | `admin_decide_pharmacy_verification` |
| `code_invalid` | Written challenge code in photo is missing, incorrect, illegible, or expired | `admin_decide_pharmacy_verification` |
| `document_unreadable` | Uploaded document photo is blurry, truncated, dark, low-resolution, or unreadable | `admin_decide_pharmacy_verification` |
| `document_suspicious` | Uploaded document shows evidence of tampering, digital manipulation, or fabrication | `admin_decide_pharmacy_verification` |
| `authorization_missing` | Required official authorization document for lessee or partner (`lessee_partner`) is absent, expired, or invalid | `admin_decide_pharmacy_verification` |
| `other` | Other eligibility or compliance defect documented in internal admin audit notes | `admin_decide_pharmacy_verification` |

### Step 7a stable error codes

| Stable Error Code | Trigger Condition | Source |
|---|---|---|
| `unauthorized` | Caller `auth.uid()` is null | Owner & Admin RPCs |
| `profile_missing` | Caller profile record not found in `public.profiles` | Owner RPCs |
| `wrong_role` | Caller lacks `pharmacy_owner` role | `add_pharmacy`, `start_pharmacy_verification` |
| `too_many_pharmacies` | Owner already has 10 registered pharmacies | `add_pharmacy` |
| `duplicate_pharmacy` | Pharmacy with identical owner, license number, and governorate already exists | `add_pharmacy`, `update_pharmacy_details` |
| `pharmacy_not_found` | Pharmacy record not found or does not belong to caller | `update_pharmacy_details`, `start_pharmacy_verification`, `submit_pharmacy_verification` |
| `pharmacy_locked` | Pharmacy status is not `unverified`/`rejected`, or has an open pending request | `update_pharmacy_details` |
| `consent_required` | Verification consent is not true | `start_pharmacy_verification` |
| `already_verified` | Pharmacy is already verified | `start_pharmacy_verification` |
| `invalid_applicant_relation` | Applicant relation is not `license_holder`, `manager`, or `lessee_partner` | `start_pharmacy_verification` |
| `invalid_id_type` | Applicant ID type is not `syndicate_card` or `national_id` | `start_pharmacy_verification` |
| `invalid_name` | Name fails 3-word or character validation | `add_pharmacy`, `update_pharmacy_details`, `start_pharmacy_verification` |
| `invalid_license` | License number fails format/character checks | `add_pharmacy`, `update_pharmacy_details` |
| `invalid_address` | Address length < 10 or > 300 characters or has control characters | `add_pharmacy`, `update_pharmacy_details` |
| `unknown_reference` | Referenced governorate does not exist or is inactive | `add_pharmacy`, `update_pharmacy_details` |
| `request_pending` | An open verification request is already pending | `start_pharmacy_verification` |
| `too_many_attempts` | Sixth challenge generation in fixed 24-hour profile window | `start_pharmacy_verification` |
| `request_not_found` | Request does not exist or does not belong to caller / claimed target | Owner & Admin RPCs |
| `invalid_state` | Request not in required status (`draft` for submit, `pending` for admin actions) | Owner & Admin RPCs |
| `challenge_expired` | Verification challenge code expired | `submit_pharmacy_verification` |
| `missing_files` | Required JPEG evidence objects missing from Storage | `submit_pharmacy_verification` |
| `forbidden` | Caller lacks verification admin role or AAL2 MFA | Admin RPCs |
| `cannot_review_own` | Admin attempts to claim or decide their own pharmacy request | `admin_claim_pharmacy_verification`, `admin_decide_pharmacy_verification` |
| `already_claimed` | Request is actively claimed by another admin (< 20 minutes) | `admin_claim_pharmacy_verification` |
| `not_claimed_by_you` | Request claim belongs to another admin or claim lease expired | `admin_release_pharmacy_verification`, `admin_decide_pharmacy_verification` |
| `invalid_decision` | Decision is not `approve`, `reject`, or `needs_resubmission` | `admin_decide_pharmacy_verification` |
| `invalid_reason` | Reason supplied on approve, or invalid/missing on reject/resubmission | `admin_decide_pharmacy_verification` |
| `license_taken` | Pharmacy license number and governorate already verified by another pharmacy | `admin_decide_pharmacy_verification` |
| `audit_immutable` | Client or non-table-owner attempts to update or delete audit records | `pharmacy_verification_audit_immutable` trigger |

### RPC signatures and return columns

#### Owner RPCs
- `public.add_pharmacy(p_name text, p_license_holder_name text, p_manager_name text, p_license_number text, p_governorate_id smallint, p_address text) returns uuid`:
  Creates an `unverified` pharmacy row.
- `public.update_pharmacy_details(p_pharmacy_id uuid, p_name text, p_license_holder_name text, p_manager_name text, p_license_number text, p_governorate_id smallint, p_address text) returns void`:
  Updates details for an `unverified` or `rejected` pharmacy with no pending request.
- `public.start_pharmacy_verification(p_pharmacy_id uuid, p_applicant_relation text, p_applicant_id_type text, p_applicant_full_name text, p_consent boolean, p_renew boolean default false) returns table (request_id uuid, challenge_code text, challenge_expires_at timestamptz, upload_batch_id uuid)`:
  Initializes or resumes a draft verification request.
- `public.submit_pharmacy_verification(p_request_id uuid) returns void`:
  Validates evidence files and transitions request, pharmacy, and profile to `pending`.

#### Admin RPCs
- `public.admin_list_pharmacy_queue(p_limit integer default 20, p_after_submitted_at timestamptz default null, p_after_id uuid default null) returns table (request_id uuid, applicant_relation text, applicant_id_type text, submitted_at timestamptz, pharmacy_name text, license_holder_name text, manager_name text, license_number text, governorate_id smallint, governorate_name_ar text, governorate_name_en text, address text, applicant_full_name text, claimed_by_me boolean, claimed_by_other boolean, duplicate_claims_count bigint, license_already_verified boolean)`:
  Lists pending requests in oldest-first order with keyset pagination.
- `public.admin_claim_pharmacy_verification(p_request_id uuid) returns table (request_id uuid, pharmacy_id uuid, user_id uuid, applicant_relation text, applicant_id_type text, applicant_full_name text, submitted_at timestamptz, submitted_data jsonb, challenge_code text, upload_batch_id uuid)`:
  Claims a pending request for 20 minutes and returns verification metadata.
- `public.admin_release_pharmacy_verification(p_request_id uuid) returns void`:
  Releases an active claim before decision.
- `public.admin_decide_pharmacy_verification(p_request_id uuid, p_decision text, p_reason_code text) returns void`:
  Records admin decision, updates request, pharmacy, profile, and audit table.

### Concurrency and lock order

All mutating RPCs acquire row locks in strict hierarchical order:
`profile` -> `pharmacy` -> `request`.
Identifiers may be inspected prior to locking, but all assertions and checks
are revalidated under the lock. Purge marking is the documented exception:
it requires no mutation or lock on `pharmacies` and acquires `profile`, then
`request`.

### Deferred operations

- `delete_pharmacy`: Deferred. Deleting pharmacies is not supported in Step 7a.

---

## Step 14b legal consultant verification

Legal consultants use the same private `pharmacist-verification` bucket,
challenge lifetime, fixed profile attempt window, AAL2 admin gate, claim lease,
and purge RPC contracts as practitioner and pharmacy verification.

The request table is `consultant_verification_requests`; evidence slots are
`bar-front.jpg`, `bar-back.jpg`, `selfie.jpg`, and `proof.jpg`. Upload and admin
read helpers classify slots by request type, so consultant batches reject
practitioner/pharmacy-only slots and those batches reject consultant-only
slots. Pending requests and fresh drafts remain in the purge keep set. Closed,
empty consultant batches are marked in the append-only
`consultant_verification_audit` table.

New verification and renewal share the same request state machine. Renewal is
allowed only for an expired credential or during its final 30 days. Approval
upserts `consultant_credentials`, preserves `first_verified_at`, and sets
listing intent. Renewal rejection/resubmission does not downgrade an existing
verified profile. Effective directory and proposal eligibility is derived from
unexpired credential, `is_listed`, and `not is_suspended`; expiration therefore
needs no scheduled profile update.

The consultant decision hook writes an idempotent inbox-only
`consultant_verification_decided` event with `status`. The push Edge Function is
unchanged and receives no delivery for this new event because its current
localized-copy contract is exhaustive and does not yet include consultant
verification.

See `docs/LEGAL_CONSULTANTS.md` for RPC signatures, reason codes, stable errors,
shared-helper boundaries, and renewal details.
