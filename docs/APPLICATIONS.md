# Job Applications: Step 9a

## Scope

Step 9a adds practitioner application quotas, manually granted subscriptions,
immutable consented application snapshots, applicant RPCs, and pharmacy-owner
application review RPCs. The Flutter client consumes these RPCs for applying,
status display, application details, and withdrawal. It does not add payment
processing, notifications, an admin subscription UI, cover letters, chat,
reports, blocks, or ownership transfer.

## Tables and access

### `public.plans`

Plans contain `id`, unique `code`, practitioner-only `audience`, Arabic and
English names, positive `applications_included`, positive `duration_days`,
nonnegative display-only `price_piasters`, and `is_active`.

The placeholder catalog is:

| Code | Applications | Days | Placeholder price |
|---|---:|---:|---:|
| `basic_week` | 10 | 7 | 0 piasters |
| `pro_month` | 50 | 30 | 0 piasters |

Pricing has no payment behavior. Authenticated users can select active plans
through `plans_select_active`. Clients cannot write plans; anon has no access.

### `public.subscriptions`

Subscriptions contain `id`, `user_id`, `plan_id`, `status`, copied
`applications_limit`, `applications_used`, `starts_at`, `ends_at`, nullable
`granted_note`, and `created_at`. Status is `active` or `cancelled`; usage must
remain from zero through the copied limit; end must be later than start.

Authenticated users can select only their rows through
`subscriptions_select_own`. Clients have no write grants or policies. A plan
edit therefore cannot alter an already granted allowance.

### `public.applications`

Applications contain:

- UUID `id`.
- Cascading job, applicant, pharmacy, and denormalized owner references.
- Status: `submitted`, `shortlisted`, `rejected`, `hired`, or `withdrawn`.
- Quota source: `free` or `subscription`.
- A subscription reference required only for subscription consumption.
- Non-null applicant and job JSON object snapshots.
- `consented_at`, `status_changed_at`, `created_at`, and `updated_at`.
- A unique `(job_id, applicant_id)` constraint.

RLS is enabled, but applications have no client table grants or policies. All
access is through the Step 9a RPCs.

`owner_id` is intentionally copied from the job. Pharmacy ownership transfer
does not exist. A future transfer feature must define how historical and open
applications are reassigned before changing this assumption.

Indexes support applicant and job descending keyset pagination, owner lookup,
subscription references, the rolling free count, and the rolling 24-hour cap.

## Snapshot privacy and consent

Applying requires `p_consent_share = true`. The applicant snapshot stores only
the name, verified credential kind, governorate ID, university ID, graduation
year, and normalized contact phone. The job snapshot stores the title, pharmacy
name, governorate ID, and Arabic and English governorate names.

Snapshots never change after submission. Profile, practitioner, job, pharmacy,
and lookup edits do not rewrite them. Owners receive only the consented snapshot
projection and never receive applicant user IDs, email, auth metadata, or data
outside the snapshot. The applications table is not client-readable.

The caller's `auth.users.phone` is authoritative when nonblank. Otherwise the
RPC requires `p_contact_phone`. The existing
`private.normalize_egyptian_phone` helper accepts Arabic-Indic digits and the
usual `01`, `20`, `0020`, and `+20` forms, and stores canonical E.164. A present
but malformed Auth phone cannot be overridden by a parameter.

## Credential and job eligibility

Application eligibility uses `public.verified_credentials`, never
`profiles.verification_status`. The credential must expire on or after the
current Africa/Cairo calendar date. Its kind must match the job target;
`target_role = 'both'` accepts pharmacist or intern.

At application time the job must satisfy the Step 8 seeker visibility rule:

- Status is `open`.
- Expiry is later than database `now()`.
- The specific pharmacy is `verified`.
- The pharmacy has a location.

Missing and hidden jobs both raise `job_not_found`. A caller cannot apply to a
job owned by their pharmacy.

## Quota algorithm

All constants are returned by `private.application_quota_constants()`:

- Free allowance: 3 applications.
- Free rolling window: 7 days.
- Abuse cap: 20 total applications.
- Abuse rolling window: 24 hours.

The application transaction locks the applicant profile before counting or
consuming quota:

1. Count every application created within the rolling prior 24 hours,
   regardless of status or quota source. At 20, reject the request.
2. Count `quota_source = 'free'` applications within the rolling prior seven
   days. If fewer than 3, consume free quota.
3. Otherwise select an active subscription with remaining capacity where
   `starts_at <= now() and now() < ends_at`.
4. Choose the earliest `ends_at`, with subscription UUID as a deterministic
   tie-breaker, lock that row, revalidate it, and increment usage atomically.
5. If none remains, raise `quota_exhausted`.

Withdrawing, rejection, hiring, job deletion, subscription cancellation, and
profile changes never refund quota. The table check prevents usage exceeding
the copied limit. A unique job/applicant constraint permanently prevents
resubmission, including after withdrawal.

## Lock order

Mutating application functions use this hierarchy:

1. Applicant or owner profile.
2. Pharmacy and job when job visibility must be stabilized.
3. Subscription rows when quota is consumed.
4. Application row.

Identifiers may be read first without a lock, but ownership, visibility, state,
and capacity are revalidated after locks are held. The applicant profile lock
serializes free-window and hard-cap decisions for that applicant. A documented
two-session check in `supabase/verification/step9a_manual_checks.sql` verifies
that two requests cannot both consume the last free slot.

## Subscription administration

`private.grant_subscription(p_user_id uuid, p_plan_code text,
p_start timestamptz default now()) returns uuid`

This function has no public wrapper. Execute is revoked from `PUBLIC`, anon,
and authenticated and granted only to `service_role`; the database owner can
also execute it. It accepts only an active practitioner plan, locks the target
profile, copies the plan allowance, and derives the end from its duration.

SQL Editor grant example:

```sql
select private.grant_subscription(
  'REPLACE_WITH_AUTH_USER_UUID'::uuid,
  'basic_week',
  now()
) as subscription_id;

update public.subscriptions as s
set granted_note = 'Manual development grant'
where s.id = 'REPLACE_WITH_RETURNED_SUBSCRIPTION_UUID'::uuid;
```

SQL Editor cancellation example:

```sql
update public.subscriptions as s
set status = 'cancelled'
where s.id = 'REPLACE_WITH_SUBSCRIPTION_UUID'::uuid
  and s.user_id = 'REPLACE_WITH_AUTH_USER_UUID'::uuid
  and s.status = 'active'
returning s.id, s.user_id, s.status,
  s.applications_used, s.applications_limit;
```

Cancellation does not remove or refund prior applications.

## Applicant RPCs

### `get_my_entitlements()`

Returns `can_apply`, `credential_kind`, `free_limit`, `free_window_days`,
`free_used`, `free_remaining`, `free_resets_at`, `subscription_remaining`,
`subscription_ends_at`, and `total_remaining`.

`can_apply` means only that the caller has a currently valid verified
credential. It does not include quota, phone, or a particular job's state.
`free_resets_at` is the oldest in-window free application plus seven days.
Subscription remaining is summed across active, started, unexpired rows with
capacity; the returned end is the earliest such end.

### `apply_to_job(p_job_id, p_consent_share, p_contact_phone default null)`

Returns the application UUID. Its error precedence is authentication, profile,
consent, credential presence/expiry, job visibility, own-job check, role match,
duplicate, 24-hour cap, phone, quota, then insert.

### `withdraw_application(p_application_id)`

The applicant may move `submitted` or `shortlisted` to `withdrawn`. Other
states are terminal for applicant withdrawal. There is no quota refund.

### `my_applications(p_status default null, p_limit default 20,
p_after_created_at default null, p_after_id default null)`

Returns `application_id`, `job_id`, `status`, snapshot `job_title`, snapshot
`pharmacy_name`, snapshot governorate ID and names, `created_at`,
`status_changed_at`, and current `is_job_available`. It uses newest-first
`(created_at, id)` keyset pagination, clamps limit to 1..50, and requires both
cursor fields or neither.

### `my_applications_for_jobs(p_job_ids)`

Returns the same safe applicant projection for the caller's applications whose
job IDs are in the supplied array. Each call accepts 1 through 50 job IDs. The
client uses it to load application states for a page of job cards without N+1
requests. The private function filters by `(select auth.uid())`, so another
applicant's applications are never returned.

## Local saved jobs

Saved jobs are device-local and do not alter the applications schema. The
Flutter client stores per-user job snapshots in an encrypted Hive CE box. Its
random 256-bit AES key is stored in the existing secure storage service. No
generator or generated type adapter is used.

## Owner RPCs

### `owner_list_applications(p_job_id, p_status default null,
p_limit default 20, p_after_created_at default null,
p_after_id default null)`

Only the job owner can call it for the specified job. It returns application
ID, status timestamps, applicant snapshot name/kind, governorate and university
display names, graduation year, and contact phone. Results are newest first and
use descending `(created_at, id)` keyset pagination. It never returns applicant
ID or email.

### `owner_set_application_status(p_application_id, p_status)`

Allowed transitions:

```text
submitted -> shortlisted -> rejected
          |              -> hired
          -> rejected
          -> hired
submitted or shortlisted -> withdrawn, applicant action only
```

Rejected, hired, and withdrawn are terminal. Owner targets are restricted to
`shortlisted`, `rejected`, and `hired`.

## Stable errors

Client RPCs use: `unauthorized`, `profile_missing`, `consent_required`,
`not_verified`, `credential_expired`, `role_mismatch`, `job_not_found`,
`cannot_apply_own`, `already_applied`, `too_many_applications_today`,
`quota_exhausted`, `contact_phone_required`, `invalid_phone`,
`application_not_found`, `invalid_state`, `invalid_status`, and
`invalid_filter`.

The operator-only grant function additionally uses `user_not_found`,
`plan_not_found`, and `invalid_start`.

## Verification status

The pgTAP suite and SQL Editor checks are provided for Step 9a. They require a
database environment and were not executed during implementation because
Docker was unavailable and no remote Supabase project was accessed.
