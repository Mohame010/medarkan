-- pgTAP coverage for Step 14c legal consultations.
begin;
select * from no_plan();

insert into auth.users(id,email,phone) values
 ('14c00000-0000-4000-8000-000000000001','14c-owner1@example.com','+201000001401'),
 ('14c00000-0000-4000-8000-000000000002','14c-owner2@example.com','+201000001402'),
 ('14c00000-0000-4000-8000-000000000003','14c-consultant1@example.com','+201000001403'),
 ('14c00000-0000-4000-8000-000000000004','14c-consultant2@example.com','+201000001404'),
 ('14c00000-0000-4000-8000-000000000005','14c-unverified@example.com','+201000001405'),
 ('14c00000-0000-4000-8000-000000000006','14c-normal@example.com','+201000001406')
on conflict(id) do nothing;
insert into public.governorates(id,name_ar,name_en,is_active) overriding system value
values(1493,'محافظة اختبار 14ج','Step 14C Governorate',true)
on conflict(id) do update set is_active=true;
insert into public.bar_branches(id,name_ar,name_en,is_active) overriding system value
values(1493,'نقابة اختبار 14ج','Step 14C Bar',true)
on conflict(id) do update set is_active=true;
update public.profiles set governorate_id=1493,full_name=case id
 when '14c00000-0000-4000-8000-000000000001' then 'مالك أول للاختبار'
 when '14c00000-0000-4000-8000-000000000002' then 'مالك ثان للاختبار'
 when '14c00000-0000-4000-8000-000000000003' then 'مستشار أول للاختبار'
 when '14c00000-0000-4000-8000-000000000004' then 'مستشار ثان للاختبار'
 when '14c00000-0000-4000-8000-000000000005' then 'مستشار غير موثق'
 else 'مستخدم عادي للاختبار' end
where id::text like '14c00000-%';
insert into public.user_roles(user_id,role) values
 ('14c00000-0000-4000-8000-000000000001','pharmacy_owner'),
 ('14c00000-0000-4000-8000-000000000002','pharmacy_owner'),
 ('14c00000-0000-4000-8000-000000000003','legal_consultant'),
 ('14c00000-0000-4000-8000-000000000004','legal_consultant'),
 ('14c00000-0000-4000-8000-000000000005','legal_consultant') on conflict do nothing;
insert into public.admin_users(user_id) values('14c00000-0000-4000-8000-000000000006') on conflict do nothing;
insert into public.pharmacies(id,owner_id,name,license_holder_name,manager_name,license_number,governorate_id,address,status) values
 ('14c10000-0000-4000-8000-000000000001','14c00000-0000-4000-8000-000000000001','صيدلية المالك الأول','مالك أول للاختبار','مالك أول للاختبار','PH-14C-1',1493,'عنوان صيدلية طويل للاختبار الأول','verified'),
 ('14c10000-0000-4000-8000-000000000002','14c00000-0000-4000-8000-000000000002','صيدلية المالك الثاني','مالك ثان للاختبار','مالك ثان للاختبار','PH-14C-2',1493,'عنوان صيدلية طويل للاختبار الثاني','verified');
insert into public.consultant_profiles(user_id,bar_registration_number,bar_branch_id,bar_grade,bar_first_registration_year,bio,hourly_rate_piasters,first_verified_at,is_listed) values
 ('14c00000-0000-4000-8000-000000000003','BAR-14C-3',1493,'appeal_courts',2010,'نبذة قانونية للاختبار',20000,now()-interval '7 days',true),
 ('14c00000-0000-4000-8000-000000000004','BAR-14C-4',1493,'primary_courts',2015,'نبذة قانونية ثانية',30000,now()-interval '1 day',true),
 ('14c00000-0000-4000-8000-000000000005','BAR-14C-5',1493,'primary_courts',2020,'',25000,null,false);
insert into public.consultant_specialties(user_id,specialty_code) values
 ('14c00000-0000-4000-8000-000000000003','pharmacy_licensing_regulation'),
 ('14c00000-0000-4000-8000-000000000004','pharmacy_licensing_regulation'),
 ('14c00000-0000-4000-8000-000000000005','pharmacy_licensing_regulation');
insert into public.consultant_verification_requests(
 id,user_id,status,request_purpose,bar_registration_number,bar_branch_id,bar_grade,
 bar_first_registration_year,proof_year,upload_batch_id,challenge_code,challenge_expires_at,
 consented_at,submitted_at,submitted_full_name,reviewed_by,reviewed_at
) values
 ('14c20000-0000-4000-8000-000000000003','14c00000-0000-4000-8000-000000000003','approved','new','BAR-14C-3',1493,'appeal_courts',2010,extract(year from (now() at time zone 'Africa/Cairo'))::smallint,'14c21000-0000-4000-8000-000000000003','ABC143',now(),now(),now(),'مستشار أول للاختبار','14c00000-0000-4000-8000-000000000006',now()),
 ('14c20000-0000-4000-8000-000000000004','14c00000-0000-4000-8000-000000000004','approved','new','BAR-14C-4',1493,'primary_courts',2015,extract(year from (now() at time zone 'Africa/Cairo'))::smallint,'14c21000-0000-4000-8000-000000000004','ABC144',now(),now(),now(),'مستشار ثان للاختبار','14c00000-0000-4000-8000-000000000006',now());
insert into public.consultant_credentials(user_id,bar_registration_number,bar_branch_id,proof_year,expires_on,verified_at,first_verified_at,verified_by,request_id) values
 ('14c00000-0000-4000-8000-000000000003','BAR-14C-3',1493,extract(year from (now() at time zone 'Africa/Cairo'))::smallint,make_date(extract(year from (now() at time zone 'Africa/Cairo'))::integer,12,31),now(),now()-interval '7 days','14c00000-0000-4000-8000-000000000006','14c20000-0000-4000-8000-000000000003'),
 ('14c00000-0000-4000-8000-000000000004','BAR-14C-4',1493,extract(year from (now() at time zone 'Africa/Cairo'))::smallint,make_date(extract(year from (now() at time zone 'Africa/Cairo'))::integer,12,31),now(),now()-interval '1 day','14c00000-0000-4000-8000-000000000006','14c20000-0000-4000-8000-000000000004');

select has_table('public','legal_requests','Legal requests exist');
select has_table('public','legal_proposals','Legal proposals exist');
select has_table('public','legal_reviews','Legal reviews exist');
select has_table('public','legal_request_audit','Legal audit exists');
select ok(c.relrowsecurity,'RLS enabled on '||c.relname) from pg_catalog.pg_class c
join pg_catalog.pg_namespace n on n.oid=c.relnamespace
where n.nspname='public' and c.relname in ('legal_requests','legal_proposals','legal_reviews','legal_request_audit');
select ok(not exists(select 1 from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid=p.pronamespace,
 lateral pg_catalog.aclexplode(coalesce(p.proacl,pg_catalog.acldefault('f',p.proowner))) a
 where n.nspname in ('public','private') and p.proname in (
 'legal_request_constants','legal_consultant_snapshot','validate_legal_text','legal_phone',
 'prevent_legal_request_audit_change','refresh_consultant_legal_rating',
 'require_legal_directory_owner','can_upload_verification_file','can_read_legal_request_file',
 'mark_legal_request_files_purged','list_purgeable_verification_files',
 'mark_verification_files_purged',
 'get_my_legal_entitlements','create_legal_request_draft','publish_legal_request','cancel_legal_request',
 'my_legal_requests','get_my_consultant_entitlements','list_legal_requests','get_legal_request',
 'submit_legal_proposal','owner_list_proposals','shortlist_legal_proposal',
 'choose_legal_proposal','get_my_legal_match',
 'mark_legal_completed','submit_legal_review','withdraw_legal_proposal','decline_direct_request',
 'my_legal_proposals','my_received_reviews','list_consultants','get_consultant_public_profile',
 'list_consultant_reviews','expire_legal_requests')
 and a.grantee=0 and a.privilege_type='EXECUTE'),'PUBLIC executes no Step 14c function');
select ok(not has_function_privilege('anon','public.create_legal_request_draft(text,text,text,text,uuid,uuid,text)','execute'),'Anon cannot create requests');
select ok(not has_function_privilege('anon','public.submit_legal_proposal(uuid,text,boolean,text)','execute'),'Anon cannot submit proposals');

set local role anon;
select throws_ok($$select count(*) from public.legal_requests$$,'42501',null,'Anon cannot read requests');
select throws_ok($$select count(*) from public.legal_proposals$$,'42501',null,'Anon cannot read proposals');
set local role authenticated;
set local "request.jwt.claims" to '{"role":"authenticated"}';
select throws_ok($$select * from public.get_my_legal_entitlements()$$,null,'unauthorized','Missing subject is unauthorized');
set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000006","role":"authenticated"}';
select throws_ok($$select * from public.get_my_legal_entitlements()$$,null,'wrong_role','Owner role is required');

set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000001","role":"authenticated"}';
select throws_ok($$select * from public.create_legal_request_draft('bad','normal','Valid title','A sufficiently long legal request description.',null,null,null)$$,null,'invalid_category','Unknown category is rejected');
select throws_ok($$select * from public.create_legal_request_draft('pharmacy_licensing_regulation','bad','Valid title','A sufficiently long legal request description.',null,null,null)$$,null,'invalid_urgency','Unknown urgency is rejected');
select throws_ok($$select * from public.create_legal_request_draft('pharmacy_licensing_regulation','normal','bad','A sufficiently long legal request description.',null,null,null)$$,null,'invalid_title','Short title is rejected');
select throws_ok($$select * from public.create_legal_request_draft('pharmacy_licensing_regulation','normal','Call 01000000000','A sufficiently long legal request description.',null,null,null)$$,null,'contact_info_not_allowed','Contact information is rejected');
select throws_ok($$select * from public.create_legal_request_draft('pharmacy_licensing_regulation','normal','Valid pharmacy consultation','A sufficiently long legal request description.',null,null,null)$$,null,'pharmacy_required','New consultations require an associated pharmacy');
create temp table s14c_request on commit drop as select * from public.create_legal_request_draft(
 'pharmacy_licensing_regulation','normal','Pharmacy license question',
 'I need advice about the pharmacy licensing process and its required records.',
 '14c10000-0000-4000-8000-000000000001',null,null);
select is((select pharmacy_id from public.legal_requests
 where id=(select request_id from s14c_request)),
 '14c10000-0000-4000-8000-000000000001'::uuid,'Consultation keeps its selected pharmacy');
select is(private.can_upload_verification_file('pharmacist-verification',
 '14c00000-0000-4000-8000-000000000001/'||(select upload_batch_id from s14c_request)||'/page-1.jpg'),true,'Owner may upload a legal page');
select is(private.can_upload_verification_file('pharmacist-verification',
 '14c00000-0000-4000-8000-000000000001/'||(select upload_batch_id from s14c_request)||'/bar-front.jpg'),false,'Legal batch rejects verification slots');
select lives_ok($$select public.publish_legal_request((select request_id from s14c_request))$$,'Draft publishes without optional attachments');

set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000005","role":"authenticated"}';
select is((select description from public.get_legal_request((select request_id from s14c_request))),
 'I need advice about the pharmacy licensing process and its required records.','Unverified consultant can read the request description');
select is((select description from public.list_legal_requests(null,null,null,100,null,null)
 where request_id=(select request_id from s14c_request)),
 'I need advice about the pharmacy licensing process and its required records.','Unverified consultant sees the description in request summaries');
select is((select pharmacy_name from public.get_legal_request((select request_id from s14c_request))),
 'صيدلية المالك الأول','Consultant sees the requesting pharmacy name');
select is((select pharmacy_name from public.list_legal_requests(null,null,null,100,null,null,'صيدلية')
 where request_id=(select request_id from s14c_request)),
 'صيدلية المالك الأول','Pharmacy name can be searched and appears in summaries');
select throws_ok($$select public.submit_legal_proposal((select request_id from s14c_request),'A valid proposal',true,null)$$,null,'not_verified','Unverified consultant cannot propose');
set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000003","role":"authenticated"}';
select is((select free_limit from public.get_my_consultant_entitlements()),3,
 'Consultant entitlements expose the free proposal limit');
select ok((select description is not null from public.get_legal_request((select request_id from s14c_request))),'Verified consultant receives description');
select throws_ok($$select public.submit_legal_proposal((select request_id from s14c_request),'Call me on 01000000000',true,null)$$,null,'contact_info_not_allowed','Proposal contact detector runs');
create temp table s14c_proposal on commit drop as select public.submit_legal_proposal(
 (select request_id from s14c_request),'I can review the licensing record and advise on the next steps.',true,null) as id;
select is((select quota_source from public.legal_proposals where id=(select id from s14c_proposal)),'free','First public proposal consumes free quota');

set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000001","role":"authenticated"}';
select is((select count(*)::integer from public.owner_list_proposals((select request_id from s14c_request))),1,'Owner sees proposal projection');
select lives_ok($$select public.shortlist_legal_proposal((select id from s14c_proposal))$$,'Owner can shortlist an applicant');
select is((select status from public.legal_proposals where id=(select id from s14c_proposal)),
 'shortlisted','Consultant proposal records shortlist status');
select lives_ok($$select public.choose_legal_proposal((select id from s14c_proposal))$$,'Owner chooses once');
select throws_ok($$select public.choose_legal_proposal((select id from s14c_proposal))$$,null,'request_not_open','Second choice is rejected');
select is((select counterpart_phone from public.get_my_legal_match((select request_id from s14c_request))),'+201000001403','Owner sees chosen consultant phone only after match');
select is(private.can_read_legal_request_file('pharmacist-verification',
 '14c00000-0000-4000-8000-000000000001/'||(select upload_batch_id from s14c_request)||'/page-1.jpg'),false,'Owner cannot SELECT legal attachment bytes');
set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000003","role":"authenticated"}';
select is(private.can_read_legal_request_file('pharmacist-verification',
 '14c00000-0000-4000-8000-000000000001/'||(select upload_batch_id from s14c_request)||'/page-1.jpg'),true,'Chosen consultant can SELECT attachment path');
select is((select counterpart_phone from public.get_my_legal_match((select request_id from s14c_request))),'+201000001401','Chosen consultant receives owner phone after match');
set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000004","role":"authenticated"}';
select is(private.can_read_legal_request_file('pharmacist-verification',
 '14c00000-0000-4000-8000-000000000001/'||(select upload_batch_id from s14c_request)||'/page-1.jpg'),false,'Non-chosen consultant cannot SELECT attachments');
set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000006","role":"authenticated","aal":"aal2"}';
select is(private.can_read_legal_request_file('pharmacist-verification',
 '14c00000-0000-4000-8000-000000000001/'||(select upload_batch_id from s14c_request)||'/page-1.jpg'),false,'Verification admin cannot SELECT legal attachments');
set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000001","role":"authenticated"}';
select lives_ok($$select public.mark_legal_completed((select request_id from s14c_request))$$,'Owner completes matched request');
select throws_ok($$select public.submit_legal_review((select request_id from s14c_request),0,'')$$,null,'invalid_stars','Review stars are bounded');
select lives_ok($$select public.submit_legal_review((select request_id from s14c_request),5,'Professional legal advice')$$,'Owner reviews completed request');
select throws_ok($$select public.submit_legal_review((select request_id from s14c_request),5,'Again')$$,null,'already_reviewed','Review is one per request');
select is((select rating_count from public.consultant_profiles where user_id='14c00000-0000-4000-8000-000000000003'),1,'Visible review updates rating count');
set local role postgres;
update public.legal_reviews set status='hidden' where request_id=(select request_id from s14c_request);
select is((select rating_count from public.consultant_profiles where user_id='14c00000-0000-4000-8000-000000000003'),0,'Hidden review leaves aggregate');

set local role authenticated;
set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000001","role":"authenticated"}';
create temp table s14c_direct on commit drop as select * from public.create_legal_request_draft(
 'pharmacy_licensing_regulation','urgent','Direct consultant inquiry',
 'This is a private direct inquiry for the selected legal consultant only.',
 '14c10000-0000-4000-8000-000000000001',
 '14c00000-0000-4000-8000-000000000004',null);
select public.publish_legal_request((select request_id from s14c_direct));
set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000003","role":"authenticated"}';
select is((select count(*)::integer from public.list_legal_requests(null,null,null,100,null,null)
 where request_id=(select request_id from s14c_direct)),0,'Direct inquiry is invisible to other consultants');
set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000004","role":"authenticated"}';
select is((select count(*)::integer from public.list_legal_requests(null,null,null,100,null,null)
 where request_id=(select request_id from s14c_direct)),1,'Direct inquiry is visible to its target');
select lives_ok($$select public.submit_legal_proposal((select request_id from s14c_direct),'I can advise on this direct inquiry.',true,null)$$,'Target answers direct inquiry');
select is((select quota_source from public.legal_proposals where request_id=(select request_id from s14c_direct)),'direct','Direct proposal consumes no quota');

set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000001","role":"authenticated"}';
select public.cancel_legal_request((select request_id from s14c_direct));
create temp table s14c_q2 on commit drop as select * from public.create_legal_request_draft('pharmacy_licensing_regulation','normal','Second quota request','This is the second public request used for quota testing.','14c10000-0000-4000-8000-000000000001',null,null);
create temp table s14c_q3 on commit drop as select * from public.create_legal_request_draft('pharmacy_licensing_regulation','normal','Third quota request','This is the third public request used for quota testing.','14c10000-0000-4000-8000-000000000001',null,null);
create temp table s14c_q4 on commit drop as select * from public.create_legal_request_draft('pharmacy_licensing_regulation','normal','Fourth quota request','This is the fourth public request used for quota testing.','14c10000-0000-4000-8000-000000000001',null,null);
select public.publish_legal_request((select request_id from s14c_q2));
select public.publish_legal_request((select request_id from s14c_q3));
select public.publish_legal_request((select request_id from s14c_q4));
select throws_ok($$select * from public.create_legal_request_draft('pharmacy_licensing_regulation','normal','Daily cap request','This request exceeds the rolling owner creation limit.','14c10000-0000-4000-8000-000000000001',null,null)$$,null,'too_many_requests_today','Owner rolling creation cap is enforced');
set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000003","role":"authenticated"}';
select throws_ok($$select public.submit_legal_proposal(
 (select request_id from s14c_q2),repeat('a',1001),true,null)$$,
 null,'invalid_proposal','Proposal message is capped at 1000 characters');
select throws_ok($$select public.submit_legal_proposal(
 (select request_id from s14c_q3),'Offer ✨ legal support.',true,null)$$,
 null,'invalid_proposal','Unsupported proposal symbols are rejected');
select throws_ok($$select public.submit_legal_proposal(
 (select request_id from s14c_q3),E'Valid proposal\nwith a line break',true,null)$$,
 null,'invalid_proposal','Control characters in proposals are rejected');
select lives_ok($$select public.submit_legal_proposal(
 (select request_id from s14c_q2),repeat('a',1000),true,null)$$,
 'A 1000-character proposal is accepted');
select public.submit_legal_proposal((select request_id from s14c_q3),'Third free proposal for rolling quota.',true,null);
select throws_ok($$select public.submit_legal_proposal((select request_id from s14c_q4),'This proposal has no remaining quota.',true,null)$$,null,'quota_exhausted','Fourth public proposal is exhausted without subscription');
set local role service_role;
select private.grant_subscription('14c00000-0000-4000-8000-000000000003','consultant_pro_month',now());
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000003","role":"authenticated"}';
select lives_ok($$select public.submit_legal_proposal((select request_id from s14c_q4),'Subscription proposal after free allowance.',true,null)$$,'Subscription follows exhausted free quota');
select is((select quota_source from public.legal_proposals where request_id=(select request_id from s14c_q4)),'subscription','Earliest active subscription is consumed');
select is((select public_proposal_limit from private.legal_request_constants()),15,'Public request proposal cap is centralized at fifteen');

set local role authenticated;
set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000001","role":"authenticated"}';
select is((select count(*)::integer from public.list_consultants('pharmacy_licensing_regulation',1493,null,null,'rating',20,null,null,null,null)),2,'Directory returns listed current consultants');
select ok((select is_new from public.get_consultant_public_profile('14c00000-0000-4000-8000-000000000004')),'Recent verification is new');
select ok((select is_new from public.get_consultant_public_profile('14c00000-0000-4000-8000-000000000003')),'Exact seven-day boundary is new');
set local role postgres;
update public.consultant_profiles set first_verified_at=now()-interval '7 days 1 second'
where user_id='14c00000-0000-4000-8000-000000000003';
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"14c00000-0000-4000-8000-000000000001","role":"authenticated"}';
select ok(not (select is_new from public.get_consultant_public_profile('14c00000-0000-4000-8000-000000000003')),'Outside the seven-day boundary is not new');

set local role postgres;
insert into public.legal_requests(id,owner_id,category,urgency,title,description,governorate_id,status,upload_batch_id,owner_contact_phone,expires_at,published_at,created_at,updated_at)
values
 ('14c30000-0000-4000-8000-000000000001','14c00000-0000-4000-8000-000000000001','pharmacy_licensing_regulation','normal','Expired request','This request is old enough to expire safely.',1493,'open','14c31000-0000-4000-8000-000000000001','+201000001401',now()-interval '1 minute',now()-interval '8 days',now()-interval '8 days',now()-interval '8 days'),
 ('14c30000-0000-4000-8000-000000000002','14c00000-0000-4000-8000-000000000001','pharmacy_licensing_regulation','normal','Abandoned draft','This draft is old enough to cancel safely.',1493,'draft','14c31000-0000-4000-8000-000000000002','+201000001401',null,null,now()-interval '3 hours',now()-interval '3 hours');
set local role service_role;
select is(public.expire_legal_requests(100),2,'Expiry worker handles open and abandoned branches');
select is(public.expire_legal_requests(100),0,'Expiry worker is idempotent');
set local role postgres;
select is((select status from public.legal_requests where id='14c30000-0000-4000-8000-000000000001'),'expired','Old open request expires');
select is((select status from public.legal_requests where id='14c30000-0000-4000-8000-000000000002'),'cancelled','Old draft cancels');

-- Regression guards: earlier verification, urgent, notification, and application quota objects remain executable by their established roles/signatures.
select has_function('public','start_consultant_verification',array['smallint','boolean','boolean'],'Consultant verification remains');
select has_function('public','start_verification',array['text','text','smallint','date','integer','boolean','boolean'],'Practitioner verification remains');
select has_function('public','start_pharmacy_verification',array['uuid','text','text','text','boolean','boolean'],'Pharmacy verification remains');
select has_table('public','urgent_requests','Urgent requests remain');
select has_table('public','notifications','Notifications remain');
select has_function('private','application_quota_constants',array[]::text[],'Application quota helper remains');
select has_function('private','consultant_proposal_constants',array[]::text[],'Consultant quota helper remains');

select * from finish();
rollback;
