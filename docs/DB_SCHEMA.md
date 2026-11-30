# Database Schema Documentation

## Overview

This document describes the Supabase/PostgreSQL database schema implemented for the Med Arkan marketplace. It covers schemas, tables, constraints, indexes, RLS policies, column grants, stored procedures, triggers, and stable error codes across Steps 2, 4a, 5a, 6a, 7a, 8a, 9a, 10a, and 11a.

---

## 1. Schemas

### `private`
Internal schema for security-sensitive logic, normalization helpers, and data.
- **Grants**: Usage granted to `authenticated` for invoker function execution. All privileges revoked from `public` and `anon`.

---

## 2. Tables and Structures

### `public.admin_users`
Registry of administrative accounts capable of performing verification operations.
- **Columns**:
  - `user_id` (`uuid`, primary key, references `auth.users(id)` on delete cascade)
  - `created_at` (`timestamptz`, not null, default `now()`)
- **Access**:
  - Row Level Security: Enabled.
  - Grants: Revoked from `anon` and `authenticated`. No client policies exist.
  - Access is restricted exclusively to server-side services and security definer functions.

### `public.governorates`
Lookup table containing the 27 Egyptian governorates.
- **Columns**:
  - `id` (`smallint generated always as identity`, primary key)
  - `name_ar` (`text`, not null, unique)
  - `name_en` (`text`, not null, unique)
  - `is_active` (`boolean`, not null, default `true`)
- **Indexes**:
  - `idx_governorates_is_active` on (`is_active`)
- **Access**:
  - Row Level Security: Enabled.
  - Grants: `select` granted to `anon` and `authenticated`. Insert/Update/Delete revoked.
  - Policies:
    - `governorates_select_active`: `for select to anon, authenticated using (is_active = true)`.

### `public.universities`
Lookup table for Egyptian pharmacy faculties and universities.
- **Columns**:
  - `id` (`smallint generated always as identity`, primary key)
  - `name_ar` (`text`, not null)
  - `name_en` (`text`, not null)
  - `governorate_id` (`smallint`, not null, references `public.governorates(id)`)
  - `is_active` (`boolean`, not null, default `true`)
- **Constraints**:
  - Unique on `(name_ar, governorate_id)`
  - Unique on `(name_en, governorate_id)`
- **Indexes**:
  - `idx_universities_governorate_id` on (`governorate_id`)
  - `idx_universities_is_active` on (`is_active`)
- **Access**:
  - Row Level Security: Enabled.
  - Grants: `select` granted to `anon` and `authenticated`. Insert/Update/Delete revoked.
  - Policies:
    - `universities_select_active`: `for select to anon, authenticated using (is_active = true)`.

### `public.syndicate_branches`
Lookup table for Egyptian Syndicate branches (flat list).
- **Columns**:
  - `id` (`smallint generated always as identity`, primary key)
  - `name_ar` (`text`, not null, unique)
  - `name_en` (`text`, not null, unique)
  - `is_active` (`boolean`, not null, default `true`)
- **Indexes**:
  - `idx_syndicate_branches_is_active` on (`is_active`)
- **Access**:
  - Row Level Security: Enabled.
  - Grants: `select` granted to `anon` and `authenticated`. Insert/Update/Delete revoked.
  - Policies:
    - `syndicate_branches_select_active`: `for select to anon, authenticated using (is_active = true)`.

### `public.profiles`
User profile details. Phone numbers and emails are retained strictly in `auth.users` and are not stored in this table.
- **Columns**:
  - `id` (`uuid`, primary key, references `auth.users(id)` on delete cascade)
  - `full_name` (`text`, nullable)
  - `governorate_id` (`smallint`, nullable, references `public.governorates(id)`)
  - `preferred_locale` (`text`, not null, default `'ar'`, check in `('ar', 'en')`)
  - `verification_status` (`text`, not null, default `'unverified'`, check in `('unverified', 'pending', 'verified', 'rejected')`)
  - `created_at` (`timestamptz`, not null, default `now()`)
  - `updated_at` (`timestamptz`, not null, default `now()`)
- **Indexes**:
  - `idx_profiles_governorate_id` on (`governorate_id`)
- **Triggers**:
  - `set_profiles_updated_at`: `before update on public.profiles for each row execute function private.set_updated_at()`
  - `on_auth_user_created`: `after insert on auth.users for each row execute function private.handle_new_user()`
  - `check_profiles_name_lock`: `before update of full_name on public.profiles for each row execute function private.check_profile_name_lock()`
- **Access**:
  - Row Level Security: Enabled.
  - Grants:
    - `select (id, full_name, governorate_id, preferred_locale, verification_status, created_at, updated_at)` to `authenticated`.
    - `update (full_name, governorate_id, preferred_locale)` to `authenticated`.
    - `anon`: No privileges.
    - Insert and delete are denied to clients.
    - Direct write on `verification_status` is denied to clients.
  - Policies:
    - `profiles_select_own`: `for select to authenticated using ((select auth.uid()) = id)`
    - `profiles_update_own`: `for update to authenticated using ((select auth.uid()) = id) with check ((select auth.uid()) = id)`

### `public.user_roles`
Claimed user roles (`intern`, `pharmacist`, `pharmacy_owner`).
Users may claim multiple roles. Claimed roles grant no verified privileges; verification is handled separately.
- **Columns**:
  - `user_id` (`uuid`, not null, references `auth.users(id)` on delete cascade)
  - `role` (`text`, not null, check in `('intern', 'pharmacist', 'pharmacy_owner')`)
  - `created_at` (`timestamptz`, not null, default `now()`)
- **Primary Key**: `(user_id, role)`
- **Indexes**:
  - `idx_user_roles_user_id` on (`user_id`)
- **Access**:
  - Row Level Security: Enabled.
  - Grants: `select` granted to `authenticated`. Direct `insert`, `update`, `delete` revoked from clients.
  - Policies:
    - `user_roles_select_own`: `for select to authenticated using ((select auth.uid()) = user_id)`

### `public.practitioner_details`
Role-specific details for intern and pharmacist users.
- **Columns**:
  - `user_id` (`uuid`, primary key, references `auth.users(id)` on delete cascade)
  - `university_id` (`smallint`, not null, references `public.universities(id)`)
  - `graduation_year` (`smallint`, not null, check between 1960 and 2100)
  - `created_at` (`timestamptz`, not null, default `now()`)
- **Indexes**:
  - `idx_practitioner_details_university_id` on (`university_id`)
- **Access**:
  - Row Level Security: Enabled.
  - Grants: `select` granted to `authenticated`. Direct `insert`, `update`, `delete` revoked from clients.
  - Policies:
    - `practitioner_details_select_own`: `for select to authenticated using ((select auth.uid()) = user_id)`

### `public.pharmacies`
Registered pharmacy establishments claimed by pharmacy owners.
- **Columns**:
  - `id` (`uuid`, primary key, default `gen_random_uuid()`)
  - `owner_id` (`uuid`, not null, references `auth.users(id)` on delete cascade)
  - `name` (`text`, not null)
  - `license_holder_name` (`text`, not null)
  - `manager_name` (`text`, not null)
  - `license_number` (`text`, not null)
  - `governorate_id` (`smallint`, not null, references `public.governorates(id)`)
  - `address` (`text`, not null)
  - `status` (`text`, not null, default `'unverified'`, check in `('unverified', 'pending', 'verified', 'rejected')`)
  - `created_at` (`timestamptz`, not null, default `now()`)
  - `updated_at` (`timestamptz`, not null, default `now()`)
  - `location` (`extensions.geography(POINT, 4326)`, nullable, server-only)
  - `location_set` (`boolean`, stored generated as `location is not null`)
- **Indexes**:
  - `idx_pharmacies_owner_id` on (`owner_id`)
  - `idx_pharmacies_governorate_id` on (`governorate_id`)
  - `uq_pharmacies_owner_license_governorate` (unique index on `(owner_id, license_number, governorate_id)`)
  - `idx_pharmacies_verified_license_unique` (unique partial index on `(license_number, governorate_id) where status = 'verified'`)
  - `idx_pharmacies_location` (GiST on `location`)
- **Triggers**:
  - `set_pharmacies_updated_at`: `before update on public.pharmacies for each row execute function private.set_updated_at()`
- **Access**:
  - Row Level Security: Enabled.
  - Grants: authenticated has column-level SELECT on all previously readable columns plus `location_set`; `location` is excluded. Direct `insert`, `update`, `delete` remain revoked from clients.
  - Policies:
    - `pharmacies_select_own`: `for select to authenticated using ((select auth.uid()) = owner_id)`

### `public.jobs` (Step 8a)

Owner-managed pharmacy listings. Columns, constraints, indexes, RLS, grants,
RPC signatures, visibility rules, limits, state transitions, and stable errors
are documented in `docs/JOBS.md`.

- RLS is enabled.
- Authenticated owners have column-level SELECT on their own rows through
  `jobs_select_own`, using `owner_id = (select auth.uid())`.
- Clients have no direct INSERT, UPDATE, or DELETE access.
- Non-owner browsing is available only through `search_jobs` and
  `get_job_details`.
- Job publication is authorized against the locked specific pharmacy's
  `pharmacies.status = 'verified'` and non-null location, never against
  `profiles.verification_status`.

### Step 9a application tables

`public.plans`, `public.subscriptions`, and `public.applications` implement
plan-based practitioner application quotas and the applicant/owner application
workflow. Their complete columns, constraints, indexes, RLS policies, grants,
RPC signatures, state machine, quota algorithm, lock order, privacy model, and
operator procedures are documented in `docs/APPLICATIONS.md`.

- Authenticated clients can select active plans.
- Authenticated clients can select only their own subscriptions.
- Applications have no client table privileges or RLS policies; all access is
  through narrowly scoped RPCs.
- Applying uses `verified_credentials` and the Step 8 seeker visibility rule,
  never `profiles.verification_status`.
- Consent-backed applicant and job snapshots are immutable.
- Free and subscription quota consumption occurs atomically under the caller's
  profile lock.

### Step 10a notification tables

`public.notification_preferences`, `public.device_tokens`,
`public.notifications`, `public.notification_push_daily_usage`, and
`public.notification_deliveries` implement the authenticated inbox and
transactional push outbox. Complete columns, indexes, RPC contracts, event
triggers, privacy rules, daily cap, and delivery state machine are documented
in `docs/NOTIFICATIONS.md`.

- All five tables have RLS enabled and no client table privileges or policies.
- Authenticated users use own-row RPCs; FCM tokens are never returned.
- Only `service_role` can claim or complete delivery rows.
- New applications, owner status changes, and verification audit decisions
  create notifications in the same database transaction as their source event.
- Only `new_application` push is capped at 20 per Africa/Cairo calendar day;
  inbox creation and important decision pushes remain uncapped.

### `public.verification_requests`
Practitioner identity-evidence requests. This table stores submission history; administrator decisions and file deletion are Step 6.
- **Columns**:
  - `id` (`uuid`, primary key, default `extensions.gen_random_uuid()`)
  - `user_id` (`uuid`, not null, references `auth.users(id)` on delete cascade)
  - `kind` (`text`, check `pharmacist` or `intern`)
  - `document_type` (`text`, check `syndicate_card`, `intern_card`, or `enrollment_certificate`)
  - `status` (`text`, not null, default `draft`, check `draft`, `pending`, `needs_resubmission`, `approved`, or `rejected`)
  - `registration_number` (`text`, nullable; pharmacist only)
  - `branch_id` (`smallint`, nullable, references `syndicate_branches(id)`; pharmacist only)
  - `claimed_expiry_date` (`date`)
  - `upload_batch_id` (`uuid`, not null)
  - `challenge_code` (`text`, six characters)
  - `challenge_expires_at` (`timestamptz`, not null)
  - `consented_at` (`timestamptz`, not null)
  - `submitted_at` (`timestamptz`)
  - `submitted_full_name` (`text`, server snapshot at submission)
  - `files_deleted_at` (`timestamptz`)
  - `reviewed_by`, `reviewed_at`, `reason_code`, `reviewer_message` (Step 6 fields)
  - `created_at`, `updated_at` (`timestamptz`, not null)
- **Indexes**:
  - `idx_verification_requests_user_id` on (`user_id`)
  - `idx_verification_requests_user_status` on (`user_id`, `status`)
  - `idx_verification_requests_user_batch_status` on (`user_id`, `upload_batch_id`, `status`)
  - `uq_verification_requests_one_open_per_user`, partial unique on (`user_id`) for open statuses
- **Access**:
  - RLS enabled.
  - Authenticated users can select only their own rows.
  - Client-readable columns: `id`, `user_id`, `kind`, `document_type`, `status`, `registration_number`, `branch_id`, `claimed_expiry_date`, `upload_batch_id`, `challenge_code`, `challenge_expires_at`, `submitted_at`, `created_at`, and `updated_at`.
  - Client access to `submitted_full_name`, reviewer fields, and direct writes is denied.
  - The client can read `user_id` only on rows allowed by the own-row RLS policy; it is not used as an authorization grant.

Step 6a adds nullable `claimed_by uuid references auth.users(id)` and
`claimed_at timestamptz`, which must be both null or both populated. The
existing `reason_code` is constrained to the eight codes in
`docs/VERIFICATION.md` and is client-readable on own rows. Claim and reviewer
columns remain server-only. Indexes cover pending `(submitted_at, id)` queue
order, `claimed_by`, and duplicate `(branch_id, registration_number, user_id)`
claims among pending or approved rows.

### `public.verified_credentials` (Step 6a)

One current credential per user: `user_id uuid` primary key with cascading
`auth.users` FK; `kind text` checked to pharmacist or intern;
`registration_number text` and `branch_id smallint` (syndicate branch FK),
both required only for pharmacists; `expires_on date not null`,
`verified_at timestamptz not null`, `verified_by uuid not null`, and
`request_id uuid not null` with cascading verification request FK. The partial unique
index `(branch_id, registration_number) where registration_number is not null`
prevents two verified pharmacists from holding one branch/number pair. Branch
and request FK indexes are present. RLS permits authenticated users to select
only their own credential; clients have no write grant or policy.

### `public.verification_audit` (Step 6a)

`id bigint` identity primary key, `request_id uuid not null`,
`actor_id uuid not null`, checked `action text not null`, checked nullable
`reason_code text`, and `created_at timestamptz not null default now()`.
Actions are `claimed`, `released`, `approved`, `rejected`,
`needs_resubmission`, and `files_purged`. Request/time and actor/time indexes
support audit review. RLS is enabled with no client policies or grants. A
trigger intentionally permits the table owner to update or delete rows for
controlled maintenance but blocks every non-owner; update, delete,
and truncate are revoked from every non-owner role. Step 11a removes audit rows
for a deleting subject's requests and rows attributable to a deleting
administrator. Purge actions use the all-zero UUID as a documented service
actor. No legal retention duration is asserted.

### `public.pharmacy_verification_requests` (Step 7a)
Pharmacy identity-evidence and license verification requests. Each establishment can have at most one open request at a time.
- **Columns**:
  - `id` (`uuid`, primary key, default `extensions.gen_random_uuid()`)
  - `pharmacy_id` (`uuid`, not null, references `public.pharmacies(id)` on delete cascade)
  - `user_id` (`uuid`, not null, references `auth.users(id)` on delete cascade)
  - `applicant_relation` (`text`, not null, check in `('license_holder', 'manager', 'lessee_partner')`)
  - `applicant_id_type` (`text`, not null, check in `('syndicate_card', 'national_id')`)
  - `applicant_full_name` (`text`, not null, check `char_length(applicant_full_name) between 5 and 150`)
  - `status` (`text`, not null, default `'draft'`, check in `('draft', 'pending', 'needs_resubmission', 'approved', 'rejected')`)
  - `upload_batch_id` (`uuid`, not null)
  - `challenge_code` (`text`, not null, check `char_length(challenge_code) = 6`)
  - `challenge_expires_at` (`timestamptz`, not null)
  - `consented_at` (`timestamptz`, not null)
  - `submitted_at` (`timestamptz`, nullable)
  - `submitted_data` (`jsonb`, nullable; server snapshot of pharmacy name, license_holder_name, manager_name, license_number, governorate_id, address, applicant_full_name)
  - `claimed_by` (`uuid`, nullable, references `auth.users(id)`)
  - `claimed_at` (`timestamptz`, nullable)
  - `reviewed_by` (`uuid`, nullable, references `auth.users(id)`)
  - `reviewed_at` (`timestamptz`, nullable)
  - `reason_code` (`text`, nullable, check in `('applicant_mismatch', 'license_mismatch', 'facade_mismatch', 'code_invalid', 'document_unreadable', 'document_suspicious', 'authorization_missing', 'other')`)
  - `files_deleted_at` (`timestamptz`, nullable)
  - `created_at` (`timestamptz`, not null, default `now()`)
  - `updated_at` (`timestamptz`, not null, default `now()`)
- **Constraints**:
  - `pharmacy_verification_requests_claim_pair_check`: `check ((claimed_by is null) = (claimed_at is null))`
- **Indexes**:
  - `uq_pharmacy_verification_requests_one_open` (unique partial index on `(pharmacy_id) where status in ('draft', 'pending', 'needs_resubmission')`)
  - `idx_pharmacy_verification_requests_pharmacy_id` on (`pharmacy_id`)
  - `idx_pharmacy_verification_requests_user_id` on (`user_id`)
  - `idx_pharmacy_verification_requests_user_status` on (`user_id`, `status`)
  - `idx_pharmacy_verification_requests_user_batch` on (`user_id`, `upload_batch_id`, `status`)
  - `idx_pharmacy_verification_requests_pending_queue` on (`submitted_at`, `id`) where `status = 'pending'`
  - `idx_pharmacy_verification_requests_claimed_by` on (`claimed_by`) where `claimed_by is not null`
- **Triggers**:
  - `set_pharmacy_verification_requests_updated_at`: `before update on public.pharmacy_verification_requests for each row execute function private.set_updated_at()`
- **Access**:
  - Row Level Security: Enabled.
  - Grants:
    - `select (id, pharmacy_id, user_id, applicant_relation, applicant_id_type, applicant_full_name, status, upload_batch_id, challenge_code, challenge_expires_at, submitted_at, reason_code, created_at, updated_at)` granted to `authenticated`.
    - Server-only columns: `submitted_data`, `claimed_by`, `claimed_at`, `reviewed_by`, `reviewed_at`, `files_deleted_at`, and `consented_at`.
    - Direct `insert`, `update`, and `delete` revoked from clients.
  - Policies:
    - `pharmacy_verification_requests_select_own`: `for select to authenticated using ((select auth.uid()) = user_id)`

### `public.pharmacy_verification_audit` (Step 7a)
Append-only immutable audit trail recording every state change and review action on pharmacy verification requests.
- **Columns**:
  - `id` (`bigint generated always as identity`, primary key)
  - `request_id` (`uuid`, not null)
  - `actor_id` (`uuid`, not null)
  - `action` (`text`, not null, check in `('claimed', 'released', 'approved', 'rejected', 'needs_resubmission', 'files_purged')`)
  - `reason_code` (`text`, nullable, check in `('applicant_mismatch', 'license_mismatch', 'facade_mismatch', 'code_invalid', 'document_unreadable', 'document_suspicious', 'authorization_missing', 'other')`)
  - `created_at` (`timestamptz`, not null, default `now()`)
- **Indexes**:
  - `idx_pharmacy_verification_audit_request_created` on (`request_id`, `created_at`)
  - `idx_pharmacy_verification_audit_actor_created` on (`actor_id`, `created_at`)
- **Triggers**:
  - `pharmacy_verification_audit_immutable`: `before update or delete on public.pharmacy_verification_audit for each row execute function private.prevent_pharmacy_verification_audit_change()`
- **Access**:
  - Row Level Security: Enabled.
  - Grants: All privileges revoked from `public`, `anon`, `authenticated`, and `service_role`.
  - Sequence `pharmacy_verification_audit_id_seq`: All privileges revoked from `public`, `anon`, `authenticated`, and `service_role`.

### Step 6a RPCs and Storage policy

Public invoker wrappers call private security-definer implementations with an
empty search path. `get_my_admin_status()` returns admin_users membership and
JWT `aal2` independently. Queue, claim, release, and decide require
`private.is_verification_admin()` before any data access. Queue results use
oldest-first `(submitted_at, id)` pagination and clamp the limit to 1..50.
Claims last 20 minutes. Mutations lock the profile before the request and
revalidate the request after locking. Claim and decide reject self-review.
Decision writes the request, profile, current credential when approved, and
audit row in one transaction. Approval revocation is deferred.

`private.can_admin_read_verification_file(bucket_id, name)` permits a Storage
SELECT only for a canonical file in a pending request with an active claim
owned by the AAL2 admin. Authenticated Storage SELECT has this policy plus any
optional Step 5a own-draft fallback previously applied on the project.

`list_purgeable_verification_files(limit)` and
`mark_verification_files_purged(p_limit integer default 100)` are executable by `service_role` only,
through public wrappers and private implementations. `service_role` has
USAGE on `private`. The first function returns object names outside pending
and fresh-draft batches; the second processes at most 1..500 eligible requests
per call in `(user_id, id)` order, marks only closed requests after no objects
remain under the exact user/batch prefix, and writes audit entries. A reused
request qualifies again when `files_deleted_at < reviewed_at` for its new
batch. The purge listing query is O(objects x requests); this is acceptable
for the MVP's expected verification volume.
Neither deletes Storage objects. See `docs/VERIFICATION.md` for retention and
the Storage API workflow.

Step 6a stable error messages are `forbidden`, `request_not_found`,
`invalid_state`, `already_claimed`, `not_claimed_by_you`, `cannot_review_own`,
`invalid_decision`, `invalid_reason`, `invalid_expiry`, and
`registration_number_taken`.

### `public.profiles` Step 5a additions
- `verification_attempt_window_started_at` (`timestamptz`)
- `verification_attempt_count` (`integer`, not null, default `0`, check non-negative)
- These columns are server-only and are excluded from client `SELECT` and `UPDATE` grants.
- The window is fixed at 24 hours from the first generation, not extended by later generations.

### `storage.buckets` and `storage.objects` Step 5a
- Private bucket: `pharmacist-verification`.
- Public: false.
- File limit: 3 MB.
- Allowed MIME type: `image/jpeg`.
- Path: `<user_id>/<upload_batch_id>/<slot>.jpg`.
- Authenticated clients have narrowly constrained `INSERT` access through `private.can_upload_verification_file(bucket_id, name)`.
- No client `UPDATE` or `DELETE` policy exists.
- No client `SELECT` policy exists initially. If the documented development API test proves that Storage requires SELECT for its response, the optional fallback policy uses the same helper and remains limited to the caller's own active draft files.

---

## 3. Database Functions and RPCs

### `private.set_updated_at()`
- **Type**: Trigger function.
- **Language**: `plpgsql`.
- **Security**: `security definer`, `set search_path = ''`.
- **Purpose**: Sets `new.updated_at = now()`.

### `private.handle_new_user()`
- **Type**: Trigger function on `auth.users`.
- **Language**: `plpgsql`.
- **Security**: `security definer`, `set search_path = ''`.
- **Purpose**: Auto-creates a corresponding row in `public.profiles` upon signup.

### `private.is_verification_admin()`
- **Type**: Security validation function.
- **Language**: `sql`.
- **Security**: `security definer`, `stable`, `set search_path = ''`.
- **Logic**: Returns `true` if `auth.uid()` exists in `public.admin_users` AND `auth.jwt() ->> 'aal'` equals `'aal2'`. Otherwise returns `false`.
- **Grants**: Executable by `authenticated`. Revoked from `public` and `anon`.

### `private.check_profile_name_lock()`
- **Type**: Trigger function on `public.profiles`.
- **Language**: `plpgsql`.
- **Security**: Invoker context (not `security definer`), `set search_path = ''`.
- **Logic**: If `current_user in ('authenticated', 'anon')` and `old.verification_status in ('pending', 'verified')` and `new.full_name is distinct from old.full_name`, raises exception `name_locked_under_verification`. Runs without restriction for `postgres` and server-side `security definer` paths.
- **Grants**: Executable by `authenticated`. Revoked from `public` and `anon`.

### `private.clean_text(p_text text)`
- **Type**: Helper function.
- **Language**: `plpgsql`, `immutable`, `set search_path = ''`.
- **Logic**: Strips zero-width and bidi marks (`U+200B..U+200F`, `U+202A..U+202E`, `U+FEFF`), converts Arabic-Indic digits to ASCII, and collapses whitespace.
- **Grants**: Internal to `private` schema. Revoked from `public`, `anon`, and `authenticated`.

### `private.validate_personal_name(p_name text)`
- **Type**: Helper function.
- **Language**: `plpgsql`, `immutable`, `set search_path = ''`.
- **Logic**: Validates 3+ words, length 5..150, Arabic/Latin letters, space, dot, apostrophe, hyphen only; rejects digits and symbols. Raises `invalid_name` on failure.
- **Grants**: Internal to `private` schema.

### `private.validate_pharmacy_name(p_name text)`
- **Type**: Helper function.
- **Language**: `plpgsql`, `immutable`, `set search_path = ''`.
- **Logic**: Validates length 2..150, letters and digits allowed, rejects control characters. Raises `invalid_name` on failure.
- **Grants**: Internal to `private` schema.

### `private.validate_license_number(p_license text)`
- **Type**: Helper function.
- **Language**: `plpgsql`, `immutable`, `set search_path = ''`.
- **Logic**: Normalizes digits to ASCII, uppercases, removes internal spaces, checks length 2..50, matches letters, digits, `/`, and `-` only. Raises `invalid_license` on failure.
- **Grants**: Internal to `private` schema.

### `private.validate_address(p_address text)`
- **Type**: Helper function.
- **Language**: `plpgsql`, `immutable`, `set search_path = ''`.
- **Logic**: Validates length 10..300, rejects control characters. Raises `invalid_address` on failure.
- **Grants**: Internal to `private` schema.

### `public.register_practitioner(p_role text, p_full_name text, p_governorate_id smallint, p_university_id smallint, p_graduation_year smallint)`
- **Type**: RPC (Remote Procedure Call).
- **Security**: Public wrapper is `security invoker`. Implementation `private.register_practitioner` is `security definer`, `set search_path = ''`.
- **Logic**:
  1. Validates authentication (`auth.uid()`).
  2. Locks `profiles` row with `for update`; raises `profile_missing` if missing.
  3. Verifies no prior role in `user_roles`; raises `already_registered` if any role exists.
  4. Validates role (`intern` or `pharmacist`).
  5. Validates `full_name`.
  6. Validates active `governorates` and `universities` references.
  7. Validates `graduation_year` based on role against Cairo current year:
     - `pharmacist`: 1960..current_year
     - `intern`: (current_year - 1)..(current_year + 2)
  8. Updates `profiles.full_name` and `governorate_id`, verifying exactly 1 row updated.
  9. Inserts `user_roles` and `practitioner_details`.
- **Grants**: Executable by `authenticated`. Revoked from `public` and `anon`.

### `public.register_pharmacy_owner(p_full_name text, p_pharmacy_name text, p_license_holder_name text, p_manager_name text, p_license_number text, p_governorate_id smallint, p_address text)`
- **Type**: RPC (Remote Procedure Call).
- **Security**: Public wrapper is `security invoker`. Implementation `private.register_pharmacy_owner` is `security definer`, `set search_path = ''`.
- **Logic**:
  1. Validates authentication (`auth.uid()`).
  2. Locks `profiles` row with `for update`; raises `profile_missing` if missing.
  3. Verifies no prior role in `user_roles`; raises `already_registered` if any role exists.
  4. Validates `full_name`, `pharmacy_name`, `license_holder_name`, and `manager_name`.
  5. Validates `license_number` and `address`.
  6. Validates active `governorates` reference.
  7. Updates `profiles.full_name` and `governorate_id`, verifying exactly 1 row updated.
  8. Inserts `user_roles` (`pharmacy_owner`) and `pharmacies`.
- **Grants**: Executable by `authenticated`. Revoked from `public` and `anon`.

### `public.add_my_role(role text)`
- **Type**: RPC (Remote Procedure Call).
- **Security**: `security invoker`. Calls `private.add_my_role(role text)`.
- **Logic**: Validates that `role` is one of `'intern'`, `'pharmacist'`, `'pharmacy_owner'`, and inserts `(auth.uid(), role)` into `public.user_roles`.
- **Grants**: Execute revoked from `public`, `anon`, and `authenticated` (migration `20261017000005`). Role assignment is handled exclusively by the registration RPCs (`register_as_practitioner`, `register_as_pharmacy_owner`). One role per account.

### `public.remove_my_role(role text)`
- **Type**: RPC (Remote Procedure Call).
- **Security**: `security invoker`. Calls `private.remove_my_role(role text)`.
- **Logic**: Validates `role` and deletes the matching row for `auth.uid()`.
- **Grants**: Execute revoked from `public`, `anon`, and `authenticated` (migration `20261017000005`).

### `public.start_verification(...)`
- **Signature**: `start_verification(p_document_type text, p_registration_number text, p_branch_id smallint, p_claimed_expiry_date date, p_claimed_expiry_year integer, p_consent boolean, p_renew boolean default false)`.
- **Returns**: request ID, six-character challenge, challenge expiry, and upload batch ID.
- **Security**: Public invoker wrapper; private security-definer implementation with `search_path = ''`; executable only by `authenticated`.
- **Resume behavior**: An unexpired draft returns the same code, batch, and expiry without consuming an attempt. Expired drafts, `needs_resubmission`, and `p_renew = true` generate a new code and batch.
- **Rate limit**: Five actual generations in a fixed 24-hour window from the first generation. The sixth raises `too_many_attempts`.
- **Date behavior**: Intern year input is stored as December 31. Cairo calendar date is used for date-only validation; challenge expiry uses `now()`.

### `public.submit_verification(p_request_id uuid)`
- **Security**: Public invoker wrapper; private security-definer implementation with `search_path = ''`; executable only by `authenticated`.
- **Logic**: Locks the profile and request, validates draft state and challenge expiry, checks every required JPEG object, snapshots `profiles.full_name`, sets the request to `pending`, and sets `profiles.verification_status` to `pending` atomically.

### `private.can_upload_verification_file(bucket_id text, object_name text)`
- **Security**: Security definer, stable, `search_path = ''`.
- **Logic**: Validates exact `<user_id>/<upload_batch_id>/<slot>.jpg` path where `user_id = auth.uid()` and bucket is `pharmacist-verification`. Extended in Step 7a to support 9 slots: practitioner slots (`card-front`, `card-back`, `selfie`, `certificate`) checked against `public.verification_requests`, and pharmacy slots (`id-front`, `id-back`, `license`, `facade`, and `authorization` for `lessee_partner`) checked against `public.pharmacy_verification_requests`. Both require active `draft` status and unexpired challenge code.
- **Grants**: Executable by `authenticated`; revoked from `public` and `anon`.

### `private.can_admin_read_verification_file(bucket_id text, object_name text)`
- **Security**: Security definer, stable, `search_path = ''`.
- **Logic**: Enforces `private.is_verification_admin()` (AAL2 + admin_users). Validates canonical `<user_id>/<upload_batch_id>/<slot>.jpg` path for all 9 slots. Permits SELECT only if an active claim (< 20 minutes) is held by caller on a `pending` request in `public.verification_requests` or `public.pharmacy_verification_requests`.
- **Grants**: Executable by `authenticated`; revoked from `public` and `anon`.

### `public.add_pharmacy(p_name text, p_license_holder_name text, p_manager_name text, p_license_number text, p_governorate_id smallint, p_address text)`
- **Type**: RPC (Remote Procedure Call).
- **Security**: Public wrapper is `security invoker`. Implementation `private.add_pharmacy` is `security definer`, `set search_path = ''`.
- **Logic**:
  1. Validates authentication (`auth.uid()`).
  2. Locks profile row for update; raises `profile_missing` if absent.
  3. Validates `pharmacy_owner` role claim; raises `wrong_role` if absent.
  4. Enforces limit of 10 pharmacies per owner; raises `too_many_pharmacies` if count >= 10.
  5. Validates pharmacy name, license holder name, manager name, license number, and address.
  6. Validates active governorate reference.
  7. Inserts pharmacy with status `unverified`. Maps unique index violation on `(owner_id, license_number, governorate_id)` to `duplicate_pharmacy`.
- **Returns**: `uuid` (created pharmacy ID).
- **Grants**: Executable by `authenticated`. Revoked from `public` and `anon`.

### `public.update_pharmacy_details(p_pharmacy_id uuid, p_name text, p_license_holder_name text, p_manager_name text, p_license_number text, p_governorate_id smallint, p_address text)`
- **Type**: RPC (Remote Procedure Call).
- **Security**: Public wrapper is `security invoker`. Implementation `private.update_pharmacy_details` is `security definer`, `set search_path = ''`.
- **Logic**:
  1. Validates authentication (`auth.uid()`).
  2. Locks profile row for update.
  3. Locks pharmacy row for update; raises `pharmacy_not_found` if missing or not owned by caller.
  4. Verifies pharmacy status is `unverified` or `rejected` and no request is `pending`; raises `pharmacy_locked` otherwise.
  5. Validates names, license number, address, and governorate reference.
  6. Updates pharmacy fields. If status was `rejected`, resets it to `unverified`. Maps unique violation to `duplicate_pharmacy`.
- **Returns**: `void`.
- **Grants**: Executable by `authenticated`. Revoked from `public` and `anon`.

### `public.start_pharmacy_verification(p_pharmacy_id uuid, p_applicant_relation text, p_applicant_id_type text, p_applicant_full_name text, p_consent boolean, p_renew boolean default false)`
- **Type**: RPC (Remote Procedure Call).
- **Security**: Public wrapper is `security invoker`. Implementation `private.start_pharmacy_verification` is `security definer`, `set search_path = ''`.
- **Logic**:
  1. Locks profile row, then pharmacy row. Raises `pharmacy_not_found` if not owned by caller.
  2. Verifies `pharmacy_owner` role (`wrong_role`), true consent (`consent_required`), and unverified status (`already_verified` if pharmacy verified).
  3. Validates applicant relation (`invalid_applicant_relation`), applicant ID type (`invalid_id_type`), and personal name (`invalid_name`).
  4. Locks existing request in `draft`, `pending`, or `needs_resubmission` for update.
  5. Raises `request_pending` if already `pending`.
  6. If draft is unexpired and `p_renew` is false, returns existing challenge and batch without consuming an attempt.
  7. Checks 24-hour rate-limit window on profile; raises `too_many_attempts` if count >= 5. Increments attempt counter.
  8. Generates 6-character challenge code and batch ID with 30-minute expiry.
  9. Upserts request row in `draft` status, nulling out prior submission/claim/review/purge fields.
- **Returns**: `table (request_id uuid, challenge_code text, challenge_expires_at timestamptz, upload_batch_id uuid)`.
- **Grants**: Executable by `authenticated`. Revoked from `public` and `anon`.

### `public.submit_pharmacy_verification(p_request_id uuid)`
- **Type**: RPC (Remote Procedure Call).
- **Security**: Public wrapper is `security invoker`. Implementation `private.submit_pharmacy_verification` is `security definer`, `set search_path = ''`.
- **Logic**:
  1. Resolves pharmacy ID without lock, then locks rows in strict order: `profile`, `pharmacy`, `request`.
  2. Validates ownership and draft status (`request_not_found`, `invalid_state`).
  3. Verifies challenge code is unexpired (`challenge_expired`).
  4. Verifies all required JPEG objects exist in `pharmacist-verification` under `<user_id>/<upload_batch_id>/<slot>.jpg` (`id-front.jpg`, `id-back.jpg`, `license.jpg`, `facade.jpg`, plus `authorization.jpg` if `lessee_partner`); raises `missing_files` if any are absent.
  5. Snapshots pharmacy data and applicant name into `submitted_data` JSONB.
  6. Updates request status to `pending`, pharmacy status to `pending`, and profile `verification_status` to `pending` (if currently `unverified` or `rejected`).
- **Returns**: `void`.
- **Grants**: Executable by `authenticated`. Revoked from `public` and `anon`.

### `public.admin_list_pharmacy_queue(p_limit integer default 20, p_after_submitted_at timestamptz default null, p_after_id uuid default null)`
- **Type**: RPC (Remote Procedure Call).
- **Security**: Public wrapper is `security invoker`. Implementation `private.admin_list_pharmacy_queue` is `security definer`, `set search_path = ''`.
- **Logic**:
  1. Requires `private.is_verification_admin()`; raises `forbidden` if not admin or lacking AAL2 MFA.
  2. Validates cursor pair consistency (`invalid_state` if only one is null).
  3. Returns pending pharmacy requests in oldest-first `(submitted_at, id)` order with limit clamped to 1..50.
  4. Computes `claimed_by_me`, `claimed_by_other` (< 20-minute lease), `duplicate_claims_count`, and `license_already_verified`.
- **Returns**: `table (request_id uuid, applicant_relation text, applicant_id_type text, submitted_at timestamptz, pharmacy_name text, license_holder_name text, manager_name text, license_number text, governorate_id smallint, governorate_name_ar text, governorate_name_en text, address text, applicant_full_name text, claimed_by_me boolean, claimed_by_other boolean, duplicate_claims_count bigint, license_already_verified boolean)`.
- **Grants**: Executable by `authenticated`. Revoked from `public` and `anon`.

### `public.admin_claim_pharmacy_verification(p_request_id uuid)`
- **Type**: RPC (Remote Procedure Call).
- **Security**: Public wrapper is `security invoker`. Implementation `private.admin_claim_pharmacy_verification` is `security definer`, `set search_path = ''`.
- **Logic**:
  1. Enforces `private.is_verification_admin()`.
  2. Discovers user and pharmacy IDs, then locks in strict order: `profile`, `pharmacy`, `request`.
  3. Revalidates request status is `pending` (`invalid_state`).
  4. Prevents self-review (`cannot_review_own`).
  5. Checks lease: raises `already_claimed` if claimed by another admin within 20 minutes.
  6. Sets `claimed_by = auth.uid()` and `claimed_at = now()`.
  7. Inserts audit row with action `'claimed'`.
- **Returns**: `table (request_id uuid, pharmacy_id uuid, user_id uuid, applicant_relation text, applicant_id_type text, applicant_full_name text, submitted_at timestamptz, submitted_data jsonb, challenge_code text, upload_batch_id uuid)`.
- **Grants**: Executable by `authenticated`. Revoked from `public` and `anon`.

### `public.admin_release_pharmacy_verification(p_request_id uuid)`
- **Type**: RPC (Remote Procedure Call).
- **Security**: Public wrapper is `security invoker`. Implementation `private.admin_release_pharmacy_verification` is `security definer`, `set search_path = ''`.
- **Logic**:
  1. Enforces `private.is_verification_admin()`.
  2. Locks in order: `profile`, `pharmacy`, `request`.
  3. Validates request is `pending` and actively claimed by caller (`not_claimed_by_you`).
  4. Clears `claimed_by` and `claimed_at`.
  5. Inserts audit row with action `'released'`.
- **Returns**: `void`.
- **Grants**: Executable by `authenticated`. Revoked from `public` and `anon`.

### `public.admin_decide_pharmacy_verification(p_request_id uuid, p_decision text, p_reason_code text)`
- **Type**: RPC (Remote Procedure Call).
- **Security**: Public wrapper is `security invoker`. Implementation `private.admin_decide_pharmacy_verification` is `security definer`, `set search_path = ''`.
- **Logic**:
  1. Enforces `private.is_verification_admin()`.
  2. Locks in strict order: `profile`, `pharmacy`, `request`.
  3. Verifies request is `pending`, not self-review (`cannot_review_own`), and held under caller's active lease (`not_claimed_by_you`).
  4. Validates `p_decision` in `('approve', 'reject', 'needs_resubmission')` (`invalid_decision`).
  5. Validates reason code: must be null for `approve`, and one of the 8 allowed pharmacy reason codes for `reject` or `needs_resubmission` (`invalid_reason`).
  6. For `approve`: updates pharmacy status to `verified` (catches unique collision on `idx_pharmacies_verified_license_unique` and raises `license_taken`), and sets profile `verification_status` to `verified`.
  7. For `reject`: updates pharmacy status to `rejected`, and cascades profile `verification_status` to `rejected` only if profile is not already `verified` and no other pending requests exist.
  8. For `needs_resubmission`: updates pharmacy status to `unverified`, and cascades profile `verification_status` to `unverified` only if profile is not already `verified` and no other pending requests exist.
  9. Updates request status, reviewer fields, and clears claim.
  10. Inserts audit row with decision action and reason code.
- **Returns**: `void`.
- **Grants**: Executable by `authenticated`. Revoked from `public` and `anon`.

### `private.list_purgeable_verification_files(p_limit integer default 100)`
- **Type**: Storage helper function.
- **Language**: `sql`, `stable`, `security definer`, `set search_path = ''`.
- **Logic**: Returns object names in `pharmacist-verification` outside the active keep sets. Protects pending requests and fresh drafts (< 1 hour expired) for both practitioner requests (`verification_requests`) and pharmacy requests (`pharmacy_verification_requests`).
- **Grants**: Internal to `private` schema. Executable by `service_role`.

### `private.mark_verification_files_purged(p_limit integer default 100)`
- **Type**: Purge marking function.
- **Language**: `plpgsql`, `security definer`, `set search_path = ''`.
- **Logic**: Scans closed requests (`approved`, `rejected`, `needs_resubmission`) whose Storage objects under `<user_id>/<upload_batch_id>/` have been removed. Fairly interleaves practitioner and pharmacy candidates using `row_number() over (order by coalesce(reviewed_at, created_at), user_id, id)`. Locks `profile`, then `request` (intentionally omits pharmacy lock). Sets `files_deleted_at = now()` and inserts audit entry (`files_purged`) with service UUID actor `'00000000-0000-0000-0000-000000000000'`.
- **Grants**: Internal to `private` schema. Executable by `service_role`.

### `private.prevent_pharmacy_verification_audit_change()`
- **Type**: Trigger function on `public.pharmacy_verification_audit`.
- **Language**: `plpgsql`, `set search_path = ''`.
- **Logic**: Raises `audit_immutable` if `current_user` is not the table owner. Ensures audit records cannot be altered or removed by non-owner roles.

---

## 4. Stable Error Codes

Exceptions raised by registration RPCs, verification RPCs, admin review RPCs, and security triggers use exact stable error codes with no extra text:

| Stable Error Code | Trigger Condition | Source |
|---|---|---|
| `unauthorized` | Caller `auth.uid()` is null | Registration & Verification RPCs |
| `profile_missing` | Caller profile record not found in `public.profiles` or row update count != 1 | Registration & Verification RPCs |
| `already_registered` | Caller already has one or more records in `public.user_roles` | Registration RPCs |
| `invalid_role` | `p_role` is not `'intern'` or `'pharmacist'` | `register_practitioner` |
| `invalid_name` | Name has < 3 words, invalid length, invalid characters, digits, or control characters | Registration & Verification RPCs |
| `invalid_year` | Graduation year is outside the permitted role range (computed in Cairo time) | `register_practitioner` |
| `invalid_license` | License number has invalid length, spaces, or characters outside letters/digits/`/`/`-` | Registration & Pharmacy RPCs |
| `invalid_address` | Address has invalid length (< 10 or > 300) or contains control characters | Registration & Pharmacy RPCs |
| `unknown_reference` | Referenced `governorate_id` or `university_id` does not exist or is inactive | Registration & Pharmacy RPCs |
| `name_locked_under_verification` | Client attempts to modify `profiles.full_name` while `verification_status` is `pending` or `verified` | `check_profiles_name_lock` trigger |
| `wrong_role` | Caller lacks the role required by the selected document type or pharmacy action | `start_verification`, `add_pharmacy`, `start_pharmacy_verification` |
| `consent_required` | Verification consent is not true | `start_verification`, `start_pharmacy_verification` |
| `invalid_document_type` | Document is not allowed for the caller role | `start_verification` |
| `invalid_registration_number` | Pharmacist registration claim is missing or invalid | `start_verification` |
| `invalid_expiry` | Expiry input is missing or outside the allowed range | `start_verification` |
| `request_pending` | An open request is already pending | `start_verification`, `start_pharmacy_verification` |
| `already_verified` | Profile or pharmacy is already verified | `start_verification`, `start_pharmacy_verification` |
| `request_not_found` | Request does not belong to caller, or does not exist | Practitioner & Pharmacy RPCs |
| `invalid_state` | Request is not in the required status (`draft` for submit, `pending` for admin actions) | Verification & Admin RPCs |
| `challenge_expired` | Draft challenge expired | `submit_verification`, `submit_pharmacy_verification` |
| `missing_files` | Required JPEG objects are absent or invalid in Storage | `submit_verification`, `submit_pharmacy_verification` |
| `too_many_attempts` | Sixth actual generation in the fixed 24-hour window | `start_verification`, `start_pharmacy_verification` |
| `too_many_pharmacies` | Owner already has 10 registered pharmacies | `add_pharmacy` |
| `duplicate_pharmacy` | Pharmacy with identical owner, license number, and governorate already exists | `add_pharmacy`, `update_pharmacy_details` |
| `pharmacy_not_found` | Pharmacy record not found or does not belong to caller | `update_pharmacy_details`, `start_pharmacy_verification`, `submit_pharmacy_verification` |
| `pharmacy_locked` | Pharmacy status is not `unverified`/`rejected`, or has an open pending request | `update_pharmacy_details` |
| `invalid_applicant_relation` | Applicant relation is not `license_holder`, `manager`, or `lessee_partner` | `start_pharmacy_verification` |
| `invalid_id_type` | Applicant ID type is not `syndicate_card` or `national_id` | `start_pharmacy_verification` |
| `forbidden` | Caller lacks verification admin privileges or AAL2 MFA | Admin review RPCs |
| `cannot_review_own` | Admin attempts to claim or decide a request belonging to themselves | Admin review RPCs |
| `already_claimed` | Request is actively claimed by another admin (< 20-minute lease) | Admin review RPCs |
| `not_claimed_by_you` | Request claim is held by another admin or claim lease expired | Admin review RPCs |
| `invalid_decision` | Decision is not `approve`, `reject`, or `needs_resubmission` | Admin review RPCs |
| `invalid_reason` | Reason code supplied on approve, or invalid/missing on reject/resubmission | Admin review RPCs |
| `registration_number_taken` | Pharmacist registration number is already verified under another credential | `admin_decide_verification` |
| `license_taken` | Pharmacy license number and governorate already verified by another pharmacy | `admin_decide_pharmacy_verification` |
| `audit_immutable` | Non-table-owner attempts to update or delete rows in the audit log | `pharmacy_verification_audit_immutable` trigger |

### Pharmacy Reason Codes

Admin reviewers must specify exactly one reason code when rejecting a pharmacy request or requesting resubmission. Approvals have no reason code.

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

---

## 5. Step 7a Pharmacy Verification Architecture

### Request State Machine and Status Cascades

Each pharmacy establishment has an isolated verification lifecycle. A single user may own multiple pharmacies and hold multiple roles (`user_roles` membership checked via `role = 'pharmacy_owner'`).

```text
draft -> pending -> approved
                 -> rejected
                 -> needs_resubmission -> draft
```

State transitions and effects on related records:
1. `add_pharmacy`: Inserts a pharmacy with status `unverified`.
2. `update_pharmacy_details`: Permitted when pharmacy status is `unverified` or `rejected` and no pending request exists. If status was `rejected`, it resets to `unverified`.
3. `start_pharmacy_verification`:
   - Creates or resumes a `draft` request with a 6-character challenge code and upload batch.
   - Resuming an unexpired draft returns the existing challenge and batch without consuming a rate-limit attempt.
   - An expired draft, `needs_resubmission`, or `p_renew = true` generates a new challenge code and batch ID.
   - Rate limit: 5 challenge generations per fixed 24-hour window, tracked on `profiles` and shared across practitioner and all owned pharmacy requests.
4. `submit_pharmacy_verification`:
   - Transitions request status to `pending`.
   - Snapshots pharmacy details into `submitted_data` JSONB.
   - Transitions pharmacy status to `pending`.
   - Sets `profiles.verification_status` to `pending` if currently `unverified` or `rejected`.
5. `admin_decide_pharmacy_verification`:
   - `approve`: Request status becomes `approved`. Pharmacy status becomes `verified` (enforcing `idx_pharmacies_verified_license_unique`; raises `license_taken` on collision). Profile `verification_status` becomes `verified`.
   - `reject`: Request status becomes `rejected` with mandatory reason code. Pharmacy status becomes `rejected`. Profile `verification_status` becomes `rejected` only if profile is not already `verified` and no other pending requests exist for this user.
   - `needs_resubmission`: Request status becomes `needs_resubmission` with mandatory reason code. Pharmacy status becomes `unverified`. Profile `verification_status` becomes `unverified` only if profile is not already `verified` and no other pending requests exist. Next `start_pharmacy_verification` reuses the row, resets status to `draft`, and issues a new batch ID.

### Client-Readable Columns

Client access to `public.pharmacy_verification_requests` is strictly governed by RLS (`pharmacy_verification_requests_select_own`: `auth.uid() = user_id`) and explicit column grants:
- Granted to `authenticated`:
  - `id`
  - `pharmacy_id`
  - `user_id`
  - `applicant_relation`
  - `applicant_id_type`
  - `applicant_full_name`
  - `status`
  - `upload_batch_id`
  - `challenge_code`
  - `challenge_expires_at`
  - `submitted_at`
  - `reason_code`
  - `created_at`
  - `updated_at`
- Server-only (excluded from client grants): `submitted_data`, `claimed_by`, `claimed_at`, `reviewed_by`, `reviewed_at`, `files_deleted_at`, and `consented_at`.
- Direct `insert`, `update`, and `delete` privileges are completely revoked.

### Concurrency and Lock Ordering

All mutating Step 7a functions acquire locks in strict hierarchical order to avoid deadlocks:
1. `public.profiles` (`for update`)
2. `public.pharmacies` (`for update`)
3. `public.pharmacy_verification_requests` (`for update`)

RPCs may read identifiers before acquiring locks, then revalidate all status and ownership conditions after locks are held.

Purge marking (`private.mark_verification_files_purged`) is the intentional documented exception: it performs no pharmacy mutation and locks only `profile`, then `request`.

### Storage Access and Admin Download

Files are stored in the private bucket `pharmacist-verification` under canonical paths:
`<user_id>/<upload_batch_id>/<slot>.jpg` (JPEG format, maximum 3 MB).

Required slots:
- `license_holder` & `manager`: `id-front.jpg`, `id-back.jpg`, `license.jpg`, `facade.jpg`.
- `lessee_partner`: `id-front.jpg`, `id-back.jpg`, `license.jpg`, `facade.jpg`, and `authorization.jpg`.

Admins do not receive files through signed URLs. Instead, the database provides a Storage SELECT policy (`verification_objects_select_claimed_admin`) executing `private.can_admin_read_verification_file`. Admins download files directly using the Supabase Storage client (`client.storage.from('pharmacist-verification').download(path)`), valid only while their claim lease (< 20 minutes) remains active on a `pending` request.

### File Purge and Edge Function Zero-Change Rationale

Storage file cleanup is executed by the scheduled Edge Function `purge-verification-files`. The Edge Function requires zero code changes for Step 7a because:
1. Bucket-level abstraction: The function interacts with the single private bucket `pharmacist-verification` and invokes the existing RPCs `list_purgeable_verification_files` and `mark_verification_files_purged`.
2. Preserved RPC contracts: Parameter names (`p_limit`), return types (`setof text`, `integer`), and error handling contracts are unchanged.
3. Encapsulated keep sets: `private.list_purgeable_verification_files` protects active practitioner and pharmacy requests (`pending` and drafts within 1 hour of expiration) entirely in SQL.
4. Fair interleaving: `private.mark_verification_files_purged` uses `row_number() over (order by coalesce(reviewed_at, created_at), user_id, id)` to fairly interleave practitioner and pharmacy purge candidates within the bounded limit (1..500 requests per invocation).
5. Audit separation: Purge actions are recorded in `public.verification_audit` for practitioner requests and `public.pharmacy_verification_audit` for pharmacy requests using service actor `'00000000-0000-0000-0000-000000000000'`.

### Deferred Work

- `delete_pharmacy`: Deferred. Establishing pharmacy deletion semantics is out of scope for Step 7a.

---

## 6. Step 10 Notification Delivery

Notification inbox rows, preferences, device tokens, daily noisy-push counters,
and the transactional delivery outbox are documented in `docs/NOTIFICATIONS.md`.
Clients have no direct table privileges; authenticated app access uses narrow
RPCs, while delivery claims, outcomes, and cleanup are restricted to
`service_role`.

The scheduled `send-push-notifications` Edge Function claims at most 50 rows
with leased `for update skip locked` semantics and delivers through FCM HTTP
v1. It removes invalid device registrations, retries transient failures with
bounded database backoff, and never logs tokens or provider bodies.

`cleanup_old_notifications` deletes at most the requested bounded count from
each retention class. It retains notifications that still have a pending,
processing, or retry delivery. Partial indexes support terminal-delivery,
read-inbox, absolute-age, and daily-counter cleanup scans.

---

## 7. Step 11a Account Deletion

The selected policy is full erasure. The authenticated `delete-account` Edge
Function validates a fresh OTP session, removes every object under the
validated user's canonical verification Storage prefix through the Storage
API, and only then calls `auth.admin.deleteUser(userId, false)`.

The nullable `claimed_by` and `reviewed_by` foreign keys on practitioner and
pharmacy verification requests use `ON DELETE SET NULL`. The
`private.clear_verification_claim_timestamp` trigger also clears `claimed_at`
when claim ownership disappears, preserving the existing pair constraints.

`private.account_deletion_attempts` is an RLS-enabled, client-inaccessible
table keyed to `auth.users` with `ON DELETE CASCADE`. It stores only a bounded
attempt window and a short lease. The service-only
`reserve_account_deletion` RPC verifies the live `auth.sessions` row, the
five-minute OTP freshness window, the five-per-15-minute attempt limit, and
`aal2` for administrators.

The service-only `list_account_storage_objects` RPC returns at most 100 names
per keyset page and restricts results to the exact
`<validated_user_id>/` prefix in `pharmacist-verification`. It only lists
metadata; object deletion remains exclusive to the Storage API.

`private.prepare_account_hard_delete` runs before the Auth deletion cascades.
It removes notifications for applications erased by the account, erases audit
rows belonging or attributable to that account, and replaces reviewer
attribution on another user's surviving credential with the all-zero service
actor. Existing cascades then remove user-owned profiles, roles, practitioner
details, pharmacies, jobs, applications, subscriptions, verification data,
notification state and device tokens.

See `docs/ACCOUNT_DELETION.md` for request validation, ordering, retry
semantics, residual JWT behavior and required development verification.

---

## 8. Step 13 Urgent Pharmacist Service

The urgent single-day coverage workflow is implemented by migrations
`20261025000001_urgent_service.sql` and
`20261025000002_urgent_notifications.sql`, with Fawaterak payment support and
later quota-flow corrections in the `20261026000001` through
`20261027000003` urgent migrations. The full operational contract is documented
in `docs/URGENT_SERVICE.md`.

`urgent_requests` stores the owner request, requested day and hours, location
scope, offered compensation, payment state, lifecycle state, and the selected
response. `urgent_responses` stores one pharmacist response per request and
records availability and optional notes. `urgent_audit` records state-changing
actors and compact metadata without copying contact details. Direct client
writes are revoked; authenticated clients use narrow public RPC wrappers over
private security-definer implementations.

Owner plans may include a bounded urgent-request allowance and an extra-request
price. Creating a request locks the caller profile and pharmacy before choosing
and locking an eligible subscription. Included quota is consumed atomically;
otherwise the request remains awaiting payment while the app opens the hosted
Fawaterak checkout. Only a verified webhook or server-side status check can
confirm online payment, make the request live, and trigger notification fan-out.
Online requests have no manual payment reference. Cancellation restores
included quota only when the request never became live. Expiration is a bounded
service-role operation using `for update skip locked`.

Verified pharmacists can list live requests and respond once. Owners can list
responses and select at most one under row locks. Contact RPCs return a number
only to the request owner or selected pharmacist after the request is matched;
list responses and push payloads never expose contact data. Owners can later
record `completed` or `no_show`; no-show counters are maintained on the selected
pharmacist profile.

Urgent notification fan-out is capped at 100 eligible pharmacists ordered by
least-recent urgent notification. A per-user daily noisy-push limit applies,
while inbox records remain available. Owner response pushes are throttled and
non-selected pharmacists receive inbox-only closure events. Notification event
contracts, preference behavior, and delivery routing are documented in
`docs/NOTIFICATIONS.md`.
