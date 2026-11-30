-- STEP 7A PREFLIGHT: RUN THIS QUERY BEFORE APPLYING 20261017000001.
-- It must return zero rows. Resolve any rows before applying the unique index.
select p.owner_id, p.license_number, p.governorate_id, count(*) as duplicate_count
from public.pharmacies p
group by p.owner_id, p.license_number, p.governorate_id
having count(*) > 1
order by p.owner_id, p.license_number, p.governorate_id;

-- The scenarios below are for AFTER all Step 7a migrations are applied.

-- Scenario 1: add, update, start, upload, submit, aal2 claim/release/claim/approve.
begin;
insert into auth.users(id,email) values
 ('81000000-0000-0000-0000-000000000001','manual7-owner@example.com'),
 ('81000000-0000-0000-0000-000000000002','manual7-admin@example.com')
on conflict(id) do nothing;
insert into public.user_roles(user_id,role)
values('81000000-0000-0000-0000-000000000001','pharmacy_owner')
on conflict do nothing;
insert into public.admin_users(user_id)
values('81000000-0000-0000-0000-000000000002') on conflict do nothing;
insert into public.governorates(id,name_ar,name_en,is_active)
overriding system value values(981,'يدوي 7أ','Manual 7a',true)
on conflict(id) do update set is_active=true;
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"81000000-0000-0000-0000-000000000001","role":"authenticated"}';
create temp table m7_pharmacy on commit drop as
select public.add_pharmacy('صيدلية السيناريو','أحمد محمد علي','محمود حسن علي',
 'MAN-701',981,'عنوان صيدلية السيناريو الأول') id;
select public.update_pharmacy_details((select id from m7_pharmacy),
 'صيدلية السيناريو المحدثة','أحمد محمد علي','محمود حسن علي',
 'MAN-701',981,'عنوان صيدلية السيناريو الأول');
create temp table m7_start on commit drop as select *
from public.start_pharmacy_verification((select id from m7_pharmacy),
 'manager','national_id','محمود حسن علي',true);
set local role postgres;
insert into storage.objects(id,bucket_id,name,owner_id,metadata)
select extensions.gen_random_uuid(),'pharmacist-verification',
 '81000000-0000-0000-0000-000000000001/'||s.upload_batch_id||'/'||x.slot,
 '81000000-0000-0000-0000-000000000001','{"mimetype":"image/jpeg"}'::jsonb
from m7_start s cross join unnest(array[
 'id-front.jpg','id-back.jpg','license.jpg','facade.jpg'
]) x(slot);
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"81000000-0000-0000-0000-000000000001","role":"authenticated"}';
select public.submit_pharmacy_verification((select request_id from m7_start));
set local "request.jwt.claims" to '{"sub":"81000000-0000-0000-0000-000000000002","role":"authenticated","aal":"aal2"}';
select * from public.admin_list_pharmacy_queue(20,null,null)
where request_id=(select request_id from m7_start);
select * from public.admin_claim_pharmacy_verification((select request_id from m7_start));
select public.admin_release_pharmacy_verification((select request_id from m7_start));
select * from public.admin_claim_pharmacy_verification((select request_id from m7_start));
select public.admin_decide_pharmacy_verification(
 (select request_id from m7_start),'approve',null);
set local role postgres;
select p.status as pharmacy_status, r.status as request_status,
 pr.verification_status as profile_status
from public.pharmacies p
join public.pharmacy_verification_requests r on r.pharmacy_id=p.id
join public.profiles pr on pr.id=p.owner_id
where p.id=(select id from m7_pharmacy);
-- Expected: verified, approved, verified.
rollback;

-- Scenario 2: reject with a required reason.
begin;
insert into auth.users(id,email) values
 ('82000000-0000-0000-0000-000000000001','manual7-reject@example.com'),
 ('82000000-0000-0000-0000-000000000002','manual7-reject-admin@example.com')
on conflict(id) do nothing;
insert into public.user_roles(user_id,role)
values('82000000-0000-0000-0000-000000000001','pharmacy_owner') on conflict do nothing;
insert into public.admin_users(user_id)
values('82000000-0000-0000-0000-000000000002') on conflict do nothing;
insert into public.governorates(id,name_ar,name_en,is_active)
overriding system value values(981,'يدوي 7أ','Manual 7a',true)
on conflict(id) do update set is_active=true;
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"82000000-0000-0000-0000-000000000001","role":"authenticated"}';
create temp table m7_reject_pharmacy on commit drop as
select public.add_pharmacy('صيدلية الرفض','أحمد محمد علي','محمود حسن علي',
 'MAN-702',981,'عنوان صيدلية سيناريو الرفض') id;
create temp table m7_reject_start on commit drop as select *
from public.start_pharmacy_verification((select id from m7_reject_pharmacy),
 'license_holder','national_id','أحمد محمد علي',true);
set local role postgres;
insert into storage.objects(id,bucket_id,name,owner_id,metadata)
select extensions.gen_random_uuid(),'pharmacist-verification',
 '82000000-0000-0000-0000-000000000001/'||s.upload_batch_id||'/'||x.slot,
 '82000000-0000-0000-0000-000000000001','{"mimetype":"image/jpeg"}'::jsonb
from m7_reject_start s cross join unnest(array[
 'id-front.jpg','id-back.jpg','license.jpg','facade.jpg'
]) x(slot);
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"82000000-0000-0000-0000-000000000001","role":"authenticated"}';
select public.submit_pharmacy_verification((select request_id from m7_reject_start));
set local "request.jwt.claims" to '{"sub":"82000000-0000-0000-0000-000000000002","role":"authenticated","aal":"aal2"}';
select * from public.admin_claim_pharmacy_verification((select request_id from m7_reject_start));
select public.admin_decide_pharmacy_verification(
 (select request_id from m7_reject_start),'reject','license_mismatch');
set local role postgres;
select status,reason_code from public.pharmacy_verification_requests
where id=(select request_id from m7_reject_start);
-- Expected: rejected, license_mismatch.
rollback;

-- Scenario 3: approving a license already verified for another owner raises license_taken.
begin;
insert into auth.users(id,email) values
 ('83000000-0000-0000-0000-000000000001','manual7-taken1@example.com'),
 ('83000000-0000-0000-0000-000000000002','manual7-taken2@example.com'),
 ('83000000-0000-0000-0000-000000000003','manual7-taken-admin@example.com')
on conflict(id) do nothing;
insert into public.user_roles(user_id,role) values
 ('83000000-0000-0000-0000-000000000001','pharmacy_owner'),
 ('83000000-0000-0000-0000-000000000002','pharmacy_owner') on conflict do nothing;
insert into public.admin_users(user_id)
values('83000000-0000-0000-0000-000000000003') on conflict do nothing;
insert into public.governorates(id,name_ar,name_en,is_active)
overriding system value values(981,'يدوي 7أ','Manual 7a',true)
on conflict(id) do update set is_active=true;
insert into public.pharmacies(owner_id,name,license_holder_name,manager_name,
 license_number,governorate_id,address,status) values(
 '83000000-0000-0000-0000-000000000001','صيدلية مرخصة','أحمد محمد علي',
 'محمود حسن علي','MAN-TAKEN',981,'عنوان صيدلية مرخصة قائم','verified');
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"83000000-0000-0000-0000-000000000002","role":"authenticated"}';
create temp table m7_taken_pharmacy on commit drop as
select public.add_pharmacy('صيدلية مطالبة','أحمد محمد علي','محمود حسن علي',
 'MAN-TAKEN',981,'عنوان صيدلية المطالبة الثانية') id;
create temp table m7_taken_start on commit drop as select *
from public.start_pharmacy_verification((select id from m7_taken_pharmacy),
 'manager','national_id','محمود حسن علي',true);
set local role postgres;
update public.pharmacy_verification_requests set status='pending',submitted_at=now(),
 submitted_data=jsonb_build_object('pharmacy_name','صيدلية مطالبة',
 'license_holder_name','أحمد محمد علي','manager_name','محمود حسن علي',
 'license_number','MAN-TAKEN','governorate_id',981,
 'address','عنوان صيدلية المطالبة الثانية','applicant_full_name','محمود حسن علي')
where id=(select request_id from m7_taken_start);
update public.pharmacies set status='pending' where id=(select id from m7_taken_pharmacy);
set local role authenticated;
set local "request.jwt.claims" to '{"sub":"83000000-0000-0000-0000-000000000003","role":"authenticated","aal":"aal2"}';
select * from public.admin_claim_pharmacy_verification((select request_id from m7_taken_start));
-- Expected error: license_taken
do $$
begin
  begin
    perform public.admin_decide_pharmacy_verification(
      (select request_id from m7_taken_start),'approve',null);
    raise exception 'expected_license_taken';
  exception when raise_exception then
    if sqlerrm <> 'license_taken' then raise; end if;
  end;
end;
$$;
rollback;

-- Service-role happy paths for both replaced purge functions.
begin;
set local role service_role;
select * from public.list_purgeable_verification_files(1);
select public.mark_verification_files_purged(2);
rollback;
