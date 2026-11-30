# Pharmacy Jobs: Step 8a

## Structured locations and screening questions (2026-11-11)

Migration `20261111000004_job_locations_and_questions.sql` adds a structured
`center_code`, `area_code`, public street or neighborhood, and up to five
optional screening questions to each job. New job creation and editing use the
expanded RPC signatures; the older public mutation signatures are removed so
callers cannot bypass server validation. Existing rows remain readable with
null structured location fields and an empty questions array.

`get_job_details` returns the structured location and questions. Applying sends
answers through the expanded `apply_to_job` RPC. The server matches question
IDs and exact question snapshots, requires one bounded answer for every current
question, and stores answers only inside the private application snapshot.
Owners receive those answers through `owner_list_applications`.

## Stage 1 client dependency decision

geolocator pinned at 14.0.2 because 14.1.1 needs Flutter 3.38.1 / Dart
3.10 through a transitive Linux dependency; revisit when the project's Flutter
is upgraded.

The resolved Android implementation is `geolocator_android 5.1.1+1`. Android
uses foreground coarse and fine location permissions only. No background or
foreground-service location permission is requested. The package uses Google's
fused location provider when available and Android's `LocationManager` fallback
on devices without Google Play services.

The iOS usage-description key and English/Arabic `InfoPlist.strings` files are
present, but iOS integration is deferred until the project is opened on a Mac:

- Do not generate or edit the Podfile or Xcode project on Windows.
- Add the localized `InfoPlist.strings` files to the Runner target as localized
  variants in Xcode.
- In the generated Podfile, enable the geolocator_apple preprocessor flag
  `BYPASS_PERMISSION_LOCATION_ALWAYS=1` so the app requests only when-in-use
  location permission.
- Run CocoaPods, build on iOS, and verify both localized permission dialogs on
  a physical device.

## Scope

Step 8a adds pharmacy coordinates, owner-managed job listings, and authenticated
job-seeker search/detail RPCs. It does not add applications, plans, urgent
shifts, reports, notifications, ownership transfer, or client UI.

## PostGIS and pharmacy locations

Migration `20261017000006_pharmacy_locations.sql` installs PostGIS in the
`extensions` schema when it is absent. If PostGIS already exists outside that
schema, the migration fails instead of moving or recreating it. The first query
in `supabase/verification/step8a_manual_checks.sql` must be run before applying
the migrations to identify any existing installation.

`public.pharmacies.location` is `extensions.geography(POINT, 4326)` and has the
GiST index `idx_pharmacies_location`. `location_set` is a stored generated
boolean derived from `location is not null`.

Authenticated owners retain SELECT access to the pharmacy columns that were
readable before Step 8a and gain `location_set`. They do not receive SELECT
access to `location`. Existing own-row RLS remains in force.

`set_pharmacy_location(pharmacy_id, lat, lng)` requires both coordinates and
accepts only latitude 21.5 through 31.9 and longitude 24.5 through 36.9.
Coordinates cannot be cleared. An owner may overwrite a location unless the
pharmacy is verified and already has a location; that state raises
`location_locked`. A verified pharmacy with no location may set its first one.

Location review is not implemented. Before launch, verification admins must be
able to inspect the submitted pharmacy location during review, and an
admin-only RPC must be added to correct a verified pharmacy's locked location.

## Jobs table

`public.jobs` columns:

| Column | Type and rule |
|---|---|
| `id` | UUID primary key, generated with `extensions.gen_random_uuid()` |
| `pharmacy_id` | Required pharmacy FK, cascade delete |
| `owner_id` | Required `auth.users` FK, cascade delete |
| `title` | Clean public text, 5..100 characters |
| `description` | Clean public text, 20..2000 characters |
| `target_role` | `pharmacist`, `intern`, or `both` |
| `employment_type` | `full_time`, `part_time`, or `shift` |
| `governorate_id` | Required governorate FK, copied from the pharmacy at creation |
| `area` | Nullable public area name, 2..80 characters when present |
| `salary_min_piasters` | Nullable integer, 1..100,000,000 |
| `salary_max_piasters` | Nullable integer, 1..100,000,000 |
| `salary_period` | Null with no salary; otherwise `month` or `shift` |
| `housing_provided` | Required boolean, default false |
| `transport_allowance` | Required boolean, default false |
| `status` | `open` or `closed`, default `open` |
| `expires_at` | Required UTC timestamp |
| `created_at`, `updated_at` | Required UTC timestamps |

One salary bound may be supplied without the other. Whenever either bound is
present, `salary_period` is required. If both bounds are present, minimum must
not exceed maximum. Null housing and transport inputs normalize to false.

Indexes:

- `idx_jobs_open_keyset` on `(created_at desc, id desc)` for open rows.
- `idx_jobs_governorate_id` on `governorate_id`.
- `idx_jobs_pharmacy_id` on `pharmacy_id`.
- `idx_jobs_owner_created_at` on `(owner_id, created_at)`.
- `idx_jobs_open_pharmacy` on `pharmacy_id` for open rows.

Pharmacy ownership is duplicated in `owner_id` to keep own-row RLS simple.
Pharmacy ownership transfer does not exist. A transfer feature must update this
model atomically before it can be introduced.

## Grants and RLS

All job privileges are revoked from `PUBLIC`, `anon`, and `authenticated`, then
column-level SELECT for all job columns is granted to `authenticated`.
`jobs_select_own` permits direct SELECT only when
`owner_id = (select auth.uid())`. There are no client INSERT, UPDATE, or DELETE
grants or policies.

Non-owners cannot read jobs directly. Authenticated seekers, including users
with no role and users who are not verified, browse only through the RPCs.

All business logic is in `private` SECURITY DEFINER functions with an empty
search path. Public wrappers are SECURITY INVOKER. Both layers are executable
only by `authenticated`; internal validation helpers are not client-executable.

## Owner RPCs and lifecycle

Mutation lock order is always profile, pharmacy, then job. A job's pharmacy ID
may be read before locking, but ownership, relationships, state, and limits are
revalidated after locks are held.

### `set_pharmacy_location`

`set_pharmacy_location(p_pharmacy_id uuid, p_lat double precision,
p_lng double precision) returns void`

Requires ownership and `pharmacy_owner` role membership. It never relies on the
user's sole role or on `profiles.verification_status`.

### `create_job`

`create_job(p_pharmacy_id uuid, p_title text, p_description text,
p_target_role text, p_employment_type text, p_area text,
p_salary_min_piasters integer, p_salary_max_piasters integer,
p_salary_period text, p_housing_provided boolean,
p_transport_allowance boolean, p_duration_days integer) returns uuid`

The specific pharmacy must be verified and have a location. Durations are 7,
14, or 30 days. The RPC copies the locked pharmacy's governorate and sets
`expires_at` from database time.

The profile lock serializes these limits:

- No more than 10 jobs created by an owner in the rolling prior 24 hours.
- No more than 20 jobs for a pharmacy that are both `open` and unexpired.

Expired open jobs do not consume the 20-job limit.

### `update_job`

`update_job(p_job_id uuid, p_title text, p_description text,
p_target_role text, p_employment_type text, p_area text,
p_salary_min_piasters integer, p_salary_max_piasters integer,
p_salary_period text, p_housing_provided boolean,
p_transport_allowance boolean) returns void`

Only an open, unexpired job can be updated. Content validation is identical to
creation. Pharmacy, owner, governorate, status, creation time, and expiry are
not editable.

### `close_job` and `reopen_job`

- `close_job(p_job_id uuid) returns void` changes any open job to closed,
  including an expired-open job.
- `reopen_job(p_job_id uuid, p_duration_days integer) returns void` accepts a
  closed job or an open job whose expiry has passed. It sets status to open and
  assigns a fresh expiry. A still-valid open job raises `invalid_state`.

Reopen requires the pharmacy to remain verified and located, and enforces the
20 active-open-job limit while excluding the target job. It does not count as a
new creation for the rolling 24-hour limit.

State model:

```text
create -> open and unexpired
open -> closed
expired open -> closed
closed -> open with new expiry
expired open -> open with new expiry
```

## Public text and contact deterrence

Title, description, and area are normalized with `private.clean_text`. Original
input containing control characters is rejected. Contact detection rejects:

- A run of eight or more digits after Arabic-Indic digit normalization. The
  generic check does not remove separators, so `5000-7000` remains valid.
- An Egyptian mobile number after removing spaces, hyphens, dots, and
  parentheses, using `(+?20|0020|0)?1[0125][0-9]{8}`.
- `http`, `www.`, `t.me`, `wa.me`, `.com`, or an `@handle` pattern.

This is a deterrent, not a guarantee. Obfuscated contact information may evade
the checks, and false positives remain possible.

## Seeker visibility and RPCs

A job is seeker-visible only when all are true:

- Job status is `open`.
- Job expiry is later than database `now()`.
- The specific pharmacy status is `verified`.
- The pharmacy has a location.

Profile verification status is not part of this decision.

### `search_jobs`

`search_jobs(p_governorate_id smallint default null,
p_target_role text default null, p_employment_type text default null,
p_housing boolean default null, p_transport boolean default null,
p_lat double precision default null, p_lng double precision default null,
p_radius_km integer default null, p_limit integer default 20,
p_after_created_at timestamptz default null,
p_after_id uuid default null)`

Returns:

`job_id`, `title`, `target_role`, `employment_type`, `area`,
`salary_min_piasters`, `salary_max_piasters`, `salary_period`,
`housing_provided`, `transport_allowance`, `governorate_id`,
`governorate_name_ar`, `governorate_name_en`, `pharmacy_name`, `created_at`,
`expires_at`, and `distance_km`.

The RPC is STABLE. It uses descending `(created_at, id)` keyset pagination and
clamps limits to 1..50. A role filter matches the requested role or `both`.
Latitude, longitude, and radius must be supplied together; radius is 1..100 km.
PostGIS `ST_DWithin` performs radius filtering.

Distance is rounded to the nearest 0.5 km and is null without a location
filter. Stored coordinates are never returned. This does not make a location
secret: repeated searches from different coordinates can approximate the
pharmacy position.

There is no per-user or per-IP search rate limit in Step 8a. A pre-launch abuse
review must decide whether one is needed.

### `get_job_details`

`get_job_details(p_job_id uuid)` returns the search columns plus `description`.
It is STABLE and applies the identical visibility rule. Missing or hidden rows
raise `job_not_found`. Owners access their own hidden jobs through direct RLS
SELECT, not through this seeker RPC.

Neither seeker RPC returns stored coordinates, owner IDs, user IDs, phone,
email, detailed address, license information, or verification information.

## Stable errors

| Code | Meaning |
|---|---|
| `unauthorized` | No authenticated user |
| `profile_missing` | Caller profile is absent |
| `wrong_role` | Owner lacks `pharmacy_owner` membership |
| `pharmacy_not_found` | Pharmacy missing or not owned by caller |
| `pharmacy_not_verified` | Specific pharmacy is not verified |
| `pharmacy_location_required` | Pharmacy has no location |
| `location_locked` | Verified pharmacy already has a location |
| `invalid_location` | Missing, partial, non-finite, or out-of-box coordinates |
| `invalid_title` | Title fails length/control validation |
| `invalid_description` | Description fails length/control validation |
| `invalid_area` | Area fails length/control validation |
| `contact_info_not_allowed` | Public text matches a contact deterrence rule |
| `invalid_salary` | Salary values or period are inconsistent |
| `invalid_target_role` | Unsupported target role |
| `invalid_employment_type` | Unsupported employment type |
| `invalid_duration` | Duration is not 7, 14, or 30 days |
| `unknown_reference` | Supplied governorate filter is absent or inactive |
| `too_many_open_jobs` | Pharmacy already has 20 active, open jobs |
| `too_many_jobs_today` | Owner created 10 jobs in the rolling prior 24 hours |
| `job_not_found` | Job missing, foreign, or hidden from detail RPC |
| `invalid_state` | Job state/expiry does not permit the requested mutation |
| `invalid_filter` | Cursor or location/radius filter is inconsistent |

The future client implementation must map `invalid_area` to localized Arabic
and English user-facing messages. No Flutter changes are part of Step 8a.

## Verification status

The pgTAP suite and SQL Editor checks were written for this step. They were not
executed because Docker is unavailable, and no remote Supabase project was
accessed.

## Step 8c Flutter seeker client

The seeker client uses `/browse-jobs` and `/browse-jobs/:jobId`; the existing
`/jobs` routes remain reserved for owner job management. The Home browse entry
is promoted when the complete role set contains `pharmacist` or `intern`.
Owner-only accounts may still open the authenticated browse route directly.

Search calls preserve the `created_at` response string exactly and return it as
`p_after_created_at` with the matching job UUID. Results are de-duplicated by
job ID without changing server order. Filter replacements ignore late results
from superseded requests and retain the prior list while refreshing.

Distance filtering reuses the shared foreground location capture flow.
Coordinates are rounded to three decimal places before calling `search_jobs`,
held only in the screen-scoped search use case for later pages, and cleared when
the filter is removed, capture fails, or the route session closes. They are not
placed in Cubit state, router data, persistence, caches, or logs. Declining
location leaves every non-distance filter usable.

Displayed distances are approximate and rounded by the server to the nearest
0.5 km. The `get_job_details` return type includes `distance_km`, but the Step
8a migration always returns it as null. Details opened from a browse result
therefore retain that result's approximate distance in the browse Cubit; direct
detail links omit distance. No coordinates are passed to the details route.

Job descriptions are rendered as literal selectable text. The client does not
interpret Markdown or HTML and does not detect or activate links. Applying to a
job remains deferred to Step 9.
