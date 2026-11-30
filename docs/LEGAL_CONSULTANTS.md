# Legal Consultants

## Step 14c: consultations

Step 14c adds database-only legal consultation discovery and fulfillment. The
four tables `legal_requests`, `legal_proposals`, `legal_reviews`, and
`legal_request_audit` have RLS enabled and no client table grants. All client
access is through the RPC projections below; the audit is append-only.

### States and ownership

A request moves `draft -> open -> matched -> completed`. An owner may cancel a
draft or open request. The service expiry job changes an open request to
`expired` after seven days and an abandoned draft to `cancelled` after two
hours. A proposal moves from `submitted` to `withdrawn`, `chosen`, or
`rejected`; declining a direct inquiry creates a terminal `declined` proposal.
Choosing is atomic: the request is matched, one proposal is chosen, and every
other submitted proposal is rejected in the same transaction.

Only a pharmacy owner with at least one pharmacy whose own status is
`verified` can create a request. Every new request must select a verified
pharmacy owned by the caller, which supplies the request's governorate. Limits
are five created requests per rolling 24 hours, three open requests, and five
direct inquiries per rolling 24 hours.

### Attachments and retention

Legal pages use the existing private `pharmacist-verification` bucket and the
path `<owner>/<upload_batch>/page-1.jpg` through `page-8.jpg`. Only JPEG is
accepted. Upload is allowed only for the owner of a fresh draft batch. Publish
counts a contiguous page sequence; zero pages is valid. After selection, only
the chosen consultant can read pages while the request is `matched` or
`completed` and `files_deleted_at` is null. Owners, other bidders, other
consultants, and verification admins have no attachment SELECT policy.

Closed published request files become purgeable after 30 days. This value is a
placeholder pending legal review. Abandoned or cancelled unpublished drafts
become purgeable after two hours. The existing list/mark purge RPC signatures
were extended, so the Storage purge Edge Function remains unchanged.

### Privacy matrix

| Data | Owner before choice | Unverified consultant | Verified consultant | Chosen consultant | Directory user |
|---|---|---|---|---|---|
| Request title/category/urgency/governorate | Own | Public plus own direct | Public plus own direct | Yes | No |
| Description | Own | Visible request | Visible request | Yes | No |
| Attachment count | Own | Never | Visible request | Yes | No |
| Attachment bytes | No Storage SELECT | No | No while bidding | Matched/completed only | No |
| Proposal message/public consultant snapshot | Yes | Own only | Own only | Own | No |
| Consultant phone | Never before choice | Own snapshot only | Own snapshot only | Own phone is returned to owner after choice | Never |
| Pharmacy name | Own | Visible while bidding | Visible while bidding | Yes | Never |
| Owner phone | Own | Never while bidding | Never while bidding | After choice | Never |
| Bar number/branch | Never through 14c RPCs | Own 14a/14b access only | Own 14a/14b access only | Never through match RPC | Never |

Direct requests are visible only to their owner and target. Consultants can
read request descriptions and pharmacy names before verification, but only
verified consultants receive `attachment_count` or may submit a proposal.
Directory RPCs return only listed, non-suspended consultants with a credential
whose `expires_on` has not passed. Expiry is computed at read/proposal time;
`is_listed` is not trusted alone. `is_new` means
`first_verified_at >= now() - interval '7 days'`.

### Quotas

Public proposals reuse the single Step 14a source of truth,
`private.consultant_proposal_constants()`: three free proposals per rolling
seven days. The consultant profile row is locked before counting. After the
free allowance, the active consultant subscription with the earliest
`ends_at` and remaining `proposals_limit` is locked and consumed. With no
capacity the RPC raises `quota_exhausted`. Withdrawn and rejected proposals do
not refund quota. Direct-inquiry proposals use `quota_source = direct` and
consume nothing. A public request accepts at most 15 submitted proposals.

Other constants live in `private.legal_request_constants()`: seven-day open
window, two-hour draft window, 30-day placeholder retention, owner caps, and
the 15-proposal cap.

### RPC contract

Owner RPCs:

- `get_my_legal_entitlements()` returns creation eligibility, verified pharmacy
  count, remaining daily/open/direct capacity, and whether a phone fallback is
  required.
- `create_legal_request_draft(...)` returns `request_id, upload_batch_id`.
- `publish_legal_request`, `cancel_legal_request`, and
  `my_legal_requests(status, limit, after_created_at, after_id)` manage/list the
  owner's requests.
- `owner_list_proposals` returns proposal status/message plus name, years,
  rating, `is_new`, rate, and specialties. It never returns a phone.
- `choose_legal_proposal`, `get_my_legal_match`, `mark_legal_completed`, and
  `submit_legal_review` implement selection, contact exchange, completion, and
  the immutable review.

Consultant RPCs:

- `get_my_consultant_entitlements()` returns proposal eligibility,
  verification state, free remainder/reset, and subscription remainder.
- `list_legal_requests` and `get_legal_request` expose descriptions and
  pharmacy names to eligible consultants while gating `attachment_count` on
  current credentials.
- `submit_legal_proposal`, `withdraw_legal_proposal`, and
  `decline_direct_request` implement response actions.
- `my_legal_proposals` and `my_received_reviews` are keyset lists.

Return columns are intentionally fixed and privacy-minimal:

- `my_legal_requests`: `request_id, category, urgency, title, description,
  governorate_id, status, pharmacy_id, target_consultant_id, attachment_count,
  published_at, expires_at, matched_at, completed_at, created_at`.
- `list_legal_requests`: `request_id, category, urgency, governorate_id, title,
  description, attachment_count, is_direct, published_at, expires_at`;
  `get_legal_request` adds `status`.
- `owner_list_proposals`: `proposal_id, status, message, full_name,
  years_since_first_registration, rating_avg, rating_count, is_new,
  rate_snapshot_piasters, specialties, created_at`.
- `my_legal_proposals`: `proposal_id, request_id, request_title, status,
  message, quota_source, rate_snapshot_piasters, created_at`.
- `get_my_legal_match`: request fields, conditional `pharmacy_name`,
  `consultant_id`, conditional `consultant_public_data`, and
  `counterpart_phone`. Access is limited to the owner and chosen consultant.
- Directory/profile rows contain `consultant_id, full_name,
  governorate_name_ar, governorate_name_en, bio, hourly_rate_piasters,
  years_since_first_registration, rating_avg, rating_count, is_new,
  specialties`.
- Review rows contain `request_id, stars, comment, reviewer_first_name,
  governorate_name_ar, governorate_name_en, created_at`; the consultant's own
  review list additionally includes moderation `status`.

Directory RPCs require an authenticated `pharmacy_owner` role:
`list_consultants`, `get_consultant_public_profile`, and
`list_consultant_reviews`. They return no phone or bar identifier. Public
review projections expose only first name, stars/comment, governorate names,
and creation time—never owner IDs.

All chronological keysets compare the caller's raw `timestamptz` cursor and a
UUID tie-breaker. Directory cursors additionally carry the selected sort value.

### Reviews

Only the request owner can review, only after completion, and only once. Stars
are 1..5. Comments are 0..800 characters and pass the shared contact detector.
The trigger recomputes `consultant_profiles.rating_avg` and `rating_count`
transactionally from `visible` reviews only, so hiding/restoring a review also
updates the aggregate.

### Expiry job

The service-only `public.expire_legal_requests(integer)` is bounded,
idempotent, audited, and follows profile-then-request locking. Install the
five-minute schedule from `supabase/verification/step14c_cron_setup.sql` in a
trusted SQL session. Two-session selection and quota checks are documented in
`supabase/verification/step14c_manual_concurrency.sql`.

Step 14c does not add notification events or push fan-out. Existing
verification, application, and urgent notification hooks are unchanged;
consultation notifications belong to Step 14d.

### Step 14c errors

The message equals the stable code: `unauthorized`, `forbidden`,
`profile_missing`, `wrong_role`, `not_verified`, `credential_expired`,
`consultant_suspended`, `no_verified_pharmacy`, `pharmacy_required`,
`pharmacy_not_found`,
`unknown_reference`, `invalid_category`, `invalid_urgency`, `invalid_title`,
`invalid_description`, `contact_info_not_allowed`, `contact_phone_required`,
`invalid_phone`, `too_many_requests_today`, `too_many_open_requests`,
`too_many_direct_inquiries`, `request_not_found`, `request_not_open`,
`request_expired`, `invalid_state`, `missing_files`, `invalid_proposal`,
`already_proposed`, `cannot_propose_own`, `proposal_limit_reached`,
`quota_exhausted`, `consent_required`, `proposal_not_found`, `invalid_stars`,
`invalid_comment`, `already_reviewed`, `review_not_allowed`, and
`invalid_filter`.

## Step 14a scope

Step 14a adds the database foundation for legal consultants. It does not add
Flutter screens, consultant verification, verification requests, public
directory RPCs, legal requests, proposals, or notifications.

The stable role code is `legal_consultant`. Registration remains one role per
account: every registration RPC locks the caller's profile and rejects any
existing `user_roles` row with `already_registered`.

## Lookups

`public.bar_branches` contains `id`, Arabic and English display names, and
`is_active`. The migration intentionally contains no production rows. Local
development sample rows live only in `supabase/seed.sql`; a later migration
will supply the authoritative list.

`public.legal_specialties` contains a stable text `code`, Arabic and English
display names, `sort_order`, and `is_active`. The migration seeds:

- `pharmacy_licensing_regulation`
- `inspections_administrative_reports`
- `lease_property`
- `employment_labor`
- `companies_partnerships`
- `tax_insurance`
- `commercial_disputes_compensation`
- `drug_law_criminal`
- `general_civil`
- `other`

Both lookup tables expose active rows to anon and authenticated callers through
RLS and are read-only for clients.

## Consultant tables

`public.consultant_profiles` has one row per consultant and cascades from
`auth.users`. It stores the normalized bar registration number, branch, grade,
first registration year, public bio, hourly rate in piasters, server-owned
rating aggregates, first verification time, listing and suspension state, and
timestamps.

The allowed bar grades are `under_training`, `primary_courts`,
`appeal_courts`, and `cassation_courts`. The year must be from 1960 through the
current Africa/Cairo year. Bio is zero through 300 characters, rejects control
characters, and uses the same contact-information detector as public job text.
The hourly rate is 10,000 through 1,000,000 piasters.

`public.consultant_specialties` relates a consultant to specialty codes. The
registration and update RPCs enforce one through five distinct active
specialties. Clients cannot write either table. An authenticated consultant can
select only their own rows. Column grants include server-owned rating,
verification, listing, and suspension fields for owner display but grant no
write access. A future directory must use narrow RPCs; there is no public table
read policy.

## RPCs

### `register_legal_consultant`

The public security-invoker wrapper calls a private security-definer
implementation. The function:

1. Requires authentication.
2. Locks `profiles` and requires the row to exist.
3. Rejects any existing role.
4. Validates the personal name with `private.validate_personal_name`.
5. Normalizes the bar number with `private.validate_license_number`, remapping
   its error to `invalid_bar_number`.
6. Requires active governorate and bar-branch references.
7. Validates grade, Cairo year, specialties, bio, rate, and consent in that
   order.
8. Updates the profile and inserts the role, consultant profile, and specialty
   rows in one transaction.

All payload validation occurs before writes. A later insert failure rolls back
the profile and role changes with the statement transaction.

### `update_my_consultant_profile`

This RPC locks `profiles` and then `consultant_profiles`, requires the
`legal_consultant` role, and replaces only specialties, bio, and hourly rate.
It is allowed regardless of verification state.

It never changes the full name, bar registration number, branch, grade, or
first registration year. Step 14b adds the verification lifecycle and defensive
credential lock; a reviewed credential-change workflow remains future work.

Neither public RPC is executable by anon or `PUBLIC`. Internal validation and
constant functions are not client-executable.

## Plans and proposal baseline

`plans.audience` now accepts `consultant`. `plans.proposals_included` defaults
to zero. `subscriptions` copies that allowance into `proposals_limit` and
tracks `proposals_used`, constrained from zero through the copied limit.

The migration adds two commercial placeholders with zero prices:

| Code | Proposals | Duration |
|---|---:|---:|
| `consultant_pro_month` | 30 | 30 days |
| `consultant_premium_month` | 100 | 30 days |

`private.grant_subscription` remains service-only. Practitioner and owner plan
behavior is unchanged. A consultant plan requires a `legal_consultant` role and
otherwise raises the existing operator error `subscription_role_mismatch`.

The free baseline is centralized in
`private.consultant_proposal_constants()`: three proposals in a rolling seven
days. Step 14c will compute usage from proposal rows; Step 14a creates no
proposal table or client entitlement endpoint.

## Stable client errors

The message text equals the code:

| Code | Meaning |
|---|---|
| `unauthorized` | No authenticated caller |
| `profile_missing` | Required base or consultant profile is absent |
| `already_registered` | Registration found any existing role |
| `invalid_name` | Shared personal-name validation failed |
| `invalid_bar_number` | Shared license-number validation failed |
| `unknown_reference` | Governorate or bar branch is absent or inactive |
| `invalid_bar_grade` | Grade is not one of the four stable codes |
| `invalid_year` | First registration year is outside 1960 through the current Cairo year |
| `invalid_specialties` | Array has zero or over five values, duplicates, nulls, unknown codes, or inactive codes |
| `invalid_bio` | Bio is too long or contains control characters |
| `contact_info_not_allowed` | Bio matches the shared contact detector |
| `invalid_rate` | Hourly rate is outside 10,000 through 1,000,000 piasters |
| `consent_required` | Registration consent is not true |
| `wrong_role` | Profile update caller lacks the consultant role |

## Assumptions and deferred decisions

- Bar numbers are normalized at registration. Step 14b enforces uniqueness on
  approved consultant credentials while allowing competing unverified claims.
- Null bio is normalized to the empty string.
- Specialty input is exact stable codes after shared whitespace and digit
  cleanup; codes are not case-folded.
- Ratings, verification timestamps, listing, suspension, and subscription
  usage remain server-owned.
- The public directory and every cross-user profile projection are deferred.
- Reviewed changes to locked bar credential fields are deferred; Step 14b
  prevents ordinary client changes once review is pending or approved.
- Proposal counting, free-window enforcement, and paid-quota consumption are
  deferred to Step 14c.

## Step 14e three-role assumption inventory

The database constraint and dormant private role helpers are expanded in Step
14a. The following existing locations still model only intern, pharmacist, and
pharmacy owner and require coordinated client/documentation work in Step 14e:

| Location | Three-role assumption |
|---|---|
| `lib/features/onboarding/domain/entities/user_role.dart` | Enum and `fromCode` exhaustively define three values. |
| `lib/features/onboarding/presentation/screens/role_selection_screen.dart` | Exhaustive route switch and the visible role cards contain only three roles. |
| `lib/features/registration/domain/entities/registration_draft.dart` | Sealed registration drafts cover practitioner and pharmacy owner only. |
| `lib/features/registration/domain/usecases/submit_registration_draft_use_case.dart` | Exhaustive draft dispatch has only practitioner and owner RPC paths. |
| `lib/features/registration/domain/repositories/registration_repository.dart` | Repository contract exposes only practitioner and owner registration. |
| `lib/features/registration/data/repositories/registration_repository_impl.dart` | RPC calls and registration error mapping contain only the existing flows. |
| `lib/features/registration/presentation/cubit/intern_registration_cubit.dart` | Produces the intern member of the three-value role enum. |
| `lib/features/registration/presentation/cubit/pharmacist_registration_cubit.dart` | Produces the pharmacist member of the three-value role enum. |
| `lib/core/router/app_routes.dart` | Registration route constants exist only for the three original flows. |
| `lib/core/router/app_router.dart` | Registration route builders cover only the three original flows; home job promotion recognizes only pharmacist/intern. |
| `lib/core/router/app_redirect.dart` | Auth and incomplete-registration allowlists contain only the three original registration routes. |
| `lib/core/di/injection_container.dart` | Registers only the three original registration cubits and their dependencies. |
| `lib/core/l10n/app_ar.arb` and `lib/core/l10n/app_en.arb` | Role-selection and registration copy exists only for the three original roles. Generated localization files mirror this. |
| `lib/features/home/presentation/cubit/home_state.dart` and `home_cubit.dart` | Home derives only pharmacy-owner and practitioner capabilities; no consultant capability exists. |
| `test/features/onboarding/presentation/cubit/role_selection_cubit_test.dart` | Role-selection fixtures cover only the original enum values. |
| `test/features/registration/domain/usecases/prepare_registration_use_case_test.dart` | Draft preparation fixtures cover only existing drafts. |
| `test/features/registration/domain/usecases/submit_registration_draft_use_case_test.dart` | Exhaustive dispatch tests cover only practitioner and owner drafts. |
| `supabase/tests/step2_migrations.test.sql` | Historical role-helper tests exercise only the original role codes and predate the one-role registration decision. |
| `supabase/tests/step4a_registration.test.sql` | Registration regression coverage names only intern, pharmacist, and pharmacy-owner flows; Step 14a adds a separate cross-flow regression suite. |
| `docs/DB_SCHEMA.md` | The role table and legacy helper sections still state the historical three-code check. |
| `docs/STEP_11A_README.md` | Manual account-deletion setup enumerates the original three user roles plus admin. |
| `.agents/rules/00-core.md` | Project context names only intern, pharmacist, and pharmacy owner and also contains the older multi-role product statement. |
| `supabase/migrations/20261010000006_user_roles.sql` | Historical migration contains the original three-code constraint and helper definitions; it must remain immutable and is superseded by Step 14a. |

Role-specific pharmacist/intern job, verification, and urgent-service checks
are not generic three-role assumptions: those features intentionally target
their existing roles. Step 14e should not broaden those checks unless its
product scope explicitly requires it.

Step 14e resolved every Flutter location above: the enum and onboarding route
are four-role aware; the sealed draft, repository dispatch, DI, router guards,
Home capability composition, localization, and registration tests include
`legal_consultant`. The intern/pharmacist registration Cubits remain
role-specific by design. Historical SQL migrations, their regression tests,
and historical documentation remain immutable or descriptive; Step 14a is
their superseding source of truth.

## Step 14b verification

`consultant_verification_requests` records new and renewal evidence batches.
The four JPEG slots are `bar-front.jpg`, `bar-back.jpg`, `selfie.jpg`, and
`proof.jpg`, under the existing private bucket path
`<user_id>/<upload_batch_id>/<slot>.jpg`. The selfie and proof must show the
same six-character challenge code. Challenges expire after 30 minutes.

`start_consultant_verification(p_proof_year, p_consent, p_renew default false)`
locks the base profile, validates role and consent, snapshots all bar fields
from `consultant_profiles`, and issues or resumes a draft. Proof year is the
current Africa/Cairo year or the prior year. An identical unexpired draft is
returned without consuming another generation. All verification types share
five generations in one fixed 24-hour profile window.

`submit_consultant_verification(p_request_id)` requires all four owned JPEG
objects, snapshots `profiles.full_name`, and moves the request to `pending`.
A renewal submission never downgrades an already verified base profile.

Clients can read only their own request and credential projections and cannot
write verification tables. Bar number, branch, grade, and first-registration
year remain absent from the profile update RPC. The defensive bar-field trigger
also rejects authenticated direct changes while a request is pending or a
credential exists; a future verification-specific credential-change path can
run through a reviewed security-definer operation.

### Credentials and renewal

`consultant_credentials` has one row per user and a unique
`(bar_branch_id, bar_registration_number)` pair. Approval sets expiration to
December 31 of `proof_year`, updates the same credential row on renewal, and
preserves both credential and profile `first_verified_at`.

Renewal is available only when the credential is expired or expires within 30
days. A rejected or resubmission renewal never downgrades `profiles`, removes
the credential, or clears listing intent.

`consultant_profiles.is_listed` is the reviewed listing-intent flag, not the
complete visibility decision. Directory and proposal eligibility must derive
the effective state through `private.has_current_consultant_credential`: a
credential must be unexpired on the Cairo date, listing intent must be true,
and the consultant must not be suspended. Thus expiration hides the consultant
without a scheduled write. Step 14c must use the same helper before accepting
proposals.

### Admin review

The consultant queue, claim, release, and decision RPCs use the existing AAL2
verification-admin gate, oldest-first keyset pagination, 20-minute leases,
profile-then-request locking, own-review prohibition, and append-only audit
pattern. Approval upserts the credential and catches bar-number uniqueness as
`registration_number_taken`. Negative decisions require one of:

- `name_mismatch`
- `number_mismatch`
- `photo_mismatch`
- `code_invalid`
- `document_unreadable`
- `document_suspicious`
- `proof_not_current`
- `other`

The audit trigger creates an idempotent `consultant_verification_decided` inbox
event containing only `status`. It is intentionally inbox-only in Step 14b.
The unchanged push Edge Function has an exhaustive localized-copy map without
this new event; queueing it would make delivery fail. Push support therefore
requires an explicit later Edge Function contract update.

### Shared and pipeline-specific logic

Shared private helpers:

- `verification_challenge_code`: existing cryptographic six-character code
  generator.
- `issue_verification_challenge`: fixed-window attempt accounting, code, batch,
  and 30-minute expiry. Practitioner, pharmacy, and consultant start RPCs all
  call it without changing their public signatures or resume behavior.
- `verification_slot_allowed`: cross-pipeline slot classification used by both
  owner-upload and claimed-admin Storage helpers.
- `verification_lease_active`: the 20-minute ownership check used by consultant
  admin decisions and all claimed-admin Storage reads.
- Existing purge RPC signatures now cover all three request tables.

Deliberately pipeline-specific logic:

- Submission completeness remains separate because practitioner document type,
  pharmacy applicant relation, and consultant four-file proof rules differ.
- Admin queue projections remain separate because their snapshots and duplicate
  indicators have different shapes.
- Decision functions remain separate because pharmacist credentials, pharmacy
  establishment status, and consultant renewal/no-downgrade rules are not the
  same state machine.
- Audit tables remain separate because their reason-code constraints differ.

The purge Edge Function requires no change: it still calls the same two RPC
signatures against the same bucket. SQL now adds consultant keep sets,
three-type candidate interleaving, request marking, and consultant audit rows.

### Step 14b stable errors

The message equals the code: `unauthorized`, `profile_missing`, `wrong_role`,
`consent_required`, `invalid_proof_year`, `request_pending`,
`already_verified`, `request_not_found`, `invalid_state`,
`challenge_expired`, `missing_files`, `too_many_attempts`,
`renewal_not_available`, `forbidden`, `already_claimed`,
`not_claimed_by_you`, `cannot_review_own`, `invalid_decision`,
`invalid_reason`, `registration_number_taken`, and `invalid_expiry`.
