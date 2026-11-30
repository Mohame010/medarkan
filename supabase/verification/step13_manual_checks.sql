-- Step 13 manual checks. Run only against disposable development accounts.
-- Replace UUID placeholders locally; never commit personal data or credentials.

-- 1. Inspect placeholder owner plans and grant one manually.
select code,audience,name_ar,name_en,urgent_included,urgent_extra_price_piasters
from public.plans where audience='owner' order by code;
-- select private.grant_subscription('OWNER_UUID'::uuid,'owner_plus_month',now());

-- 2. As the owner JWT, inspect entitlements and create one credit request.
-- select * from public.get_my_urgent_entitlements('PHARMACY_UUID'::uuid);
-- select * from public.create_urgent_request(
--   'PHARMACY_UUID'::uuid,'الدقي',now()+interval '2 hours',8,50000,null);
-- Expected: status live, payment_status not_required, price_piasters 0.

-- 3. Exhaust the active plan/free attempts, then create another request after
-- closing or matching the previous request.
-- Expected: awaiting_payment, payment_status awaiting, payment_method online,
-- price_piasters greater than zero, and payment_reference null. The app should
-- open FawaterakPaymentScreen immediately.

-- 3b. Create a fourth request inside one rolling 24-hour window after closing
-- or matching each previous request.
-- Expected: the request is created with the same online-payment state instead
-- of returning too_many_requests_today. Any unused plan credit is preserved.

-- 4. As a verified pharmacist in the same governorate:
-- select * from public.list_urgent_requests();
-- select public.respond_to_urgent_request('REQUEST_UUID'::uuid,30,true,null);
-- Expected: one response and an owner inbox event; no phone in notification data.

-- 5. As owner, choose the response; as chosen pharmacist read the match.
-- select * from public.owner_list_urgent_responses('REQUEST_UUID'::uuid);
-- select public.choose_urgent_response('RESPONSE_UUID'::uuid);
-- select * from public.get_my_urgent_match('REQUEST_UUID'::uuid);
-- Expected: only the chosen responder can obtain owner_contact_phone.

-- 6. Force expiry for a disposable no-response request and execute as service role.
-- update public.urgent_requests set expires_at=now()-interval '1 minute'
-- where id='REQUEST_UUID'::uuid;
-- select private.expire_urgent_requests();
-- Expected: credit urgent_used decremented or paid request marked refund_due.
-- Run twice; the second result must be zero for the same rows.

-- 7. Verify direct access and admin denial with normal authenticated JWTs.
-- select * from public.urgent_responses;
-- select * from public.admin_list_urgent_payments('awaiting',20,null,null);
-- Expected: permission denied, then forbidden.

-- 8. Two-session concurrency check.
-- Session A and B: begin; call create_urgent_request for the same pharmacy.
-- Expected: one succeeds; the other blocks then returns active_request_exists.
-- Repeat choose_urgent_response for two responses to one request.
-- Expected: exactly one chosen row and one matched_response_id.
-- Withdraw one submitted response immediately before choosing it.
-- Expected: choose_urgent_response returns invalid_state and the request remains live.

-- 9. Privacy checks.
select event_type,data from public.notifications
where event_type like 'urgent_%'
  and (data ?| array['phone','email','full_name','latitude','longitude']);
-- Expected: zero rows.

-- 10. Before choosing, owner_list_urgent_responses must return null contact_phone
-- and owner_get_urgent_response_contact must return response_not_found. After a
-- successful choice, only the owner and the chosen pharmacist can obtain their
-- counterpart's number through their dedicated contact RPC.
