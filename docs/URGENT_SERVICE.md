# Urgent coverage service

## Structured request location (2026-11-11)

Migration `20261111000004_job_locations_and_questions.sql` adds center and area
codes to urgent coverage requests. The expanded creation RPC validates these
codes together with the existing public street or neighborhood field. The old
public creation signature is removed so new requests cannot omit the structured
location fields; historical requests remain readable with null codes.

## Scope

Step 13 adds a paid, structured request for a verified pharmacist to cover one
specific day at a verified and located pharmacy. It is not a monthly job, a
regulatory guarantee, or chat. Priced requests use a hosted Fawaterak checkout
inside the app. The legal wording and commercial placeholder prices require
review before public launch.

## Pricing and plans

Owner plans extend the existing `plans` and `subscriptions` tables. Money is
stored as integer piasters. `owner_pay_per_request` costs 15,000 piasters,
`owner_plus_month` contains one request and prices extras at 12,000, and
`owner_pro_month` contains three and prices extras at 10,000. These are
placeholders. Credits are consumed from the active subscription ending first.
After the three included requests allowed in a rolling 24-hour window, or after
the active plan/free-attempt balance is exhausted, the next request is created
as an online paid request and the app opens the Fawaterak checkout.

Manual grant:

```sql
select private.grant_subscription(
  'OWNER_UUID'::uuid,
  'owner_plus_month',
  now()
);
```

## Tables and privacy

- `urgent_requests` stores the public area, timing, offered daily fee, payment
  state, and an owner phone snapshot. Owners can directly select only their own
  safe columns. The phone is returned to the chosen pharmacist only through
  `get_my_urgent_match`.
- `urgent_responses` stores structured ETA and a consent-backed responder
  snapshot. It has no client table grants; owners use a narrow RPC. Contact
  details remain null until the response is chosen and the request is matched.
- `urgent_audit` is client-inaccessible and records state-changing system and
  admin actions.
- `urgent_notification_daily_usage` enforces three noisy urgent pushes per
  recipient per Cairo day.
- Priced requests use Fawaterak checkout. Online requests do not expose or use
  a manual payment reference.

No RPC returns pharmacy coordinates. Notifications contain only a request UUID
and never names, phones, emails, detailed addresses, or coordinates.

## State model

```text
awaiting_payment -> live -> matched -> completed or no_show
awaiting_payment -> cancelled
live -> expired or cancelled
```

Once a response is chosen, the matched request moves to the owner's successful
requests. It no longer blocks a new urgent request for the pharmacy and cannot
be cancelled, while its applicants remain available to the owner.

`private.make_urgent_request_live` is the single go-live transition. A credit
request calls it during creation; a paid request calls it only after the signed
Fawaterak webhook or the authenticated status-check Edge Function verifies the
payment. The status trigger performs fan-out through the existing notification
outbox in the same transaction.

## Main RPCs

Owner: `get_my_urgent_entitlements`, `get_urgent_service_overview`,
`create_urgent_request`, `my_urgent_requests`,
`owner_list_urgent_responses`, `choose_urgent_response`,
`owner_get_urgent_response_contact`, `cancel_urgent_request`, and
`owner_mark_outcome`.

The entitlement response also reports `contact_phone_required`, allowing the
owner form to request a fallback number only when the authenticated account has
no phone. The pharmacist response form accepts the same optional fallback; the
normalized number is never retained in Flutter state.

Pharmacist: `count_live_urgent_requests`, `list_urgent_requests`,
`get_urgent_request`, `respond_to_urgent_request`, `withdraw_urgent_response`,
`my_urgent_responses`, and `get_my_urgent_match`.

Admin: `admin_list_urgent_payments`, `admin_confirm_urgent_payment`, and
`admin_mark_urgent_refunded`. Existing `is_verification_admin()` enforcement
requires an aal2 administrator.

## Eligibility and limits

The owner must hold `pharmacy_owner`; the selected pharmacy must belong to the
caller, be verified, and have a location. One active request per pharmacy is
allowed. Up to three requests per owner in a rolling 24-hour window can consume
included plan credit or a free attempt; later requests use the plan's extra
price and online payment. Start time is 30 minutes through 48 hours ahead,
duration is 2, 4, or 8 hours, and offered fee is 100 through 5,000 EGP.

Responders must hold the pharmacist role and a currently valid pharmacist
credential. Consent is mandatory. The limit is ten responses per rolling 24
hours and urgent responses do not consume application quota.

## Expiry and refunds

`private.expire_urgent_requests` is bounded, idempotent, and service-only.
Schedule it every five minutes with
`supabase/verification/step13_cron_setup.sql`. Live requests expire at the
earlier of 24 hours after going live and their start time. With no response, a
credit is restored or a paid request becomes `refund_due`; any response removes
refund eligibility. Unconfirmed payment requests cancel after two hours.
Matched requests without an owner outcome auto-complete 48 hours after their
scheduled end.

The same scheduling snippet runs the bounded daily cleanup for urgent push
usage counters. Counters older than 45 Cairo days are removed in service-only
batches.

## Verification

Run `supabase test db` and then the disposable-account procedure in
`supabase/verification/step13_manual_checks.sql`. The coding environment does
not apply migrations to a remote project.
