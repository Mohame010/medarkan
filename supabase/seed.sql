-- Dev Seed File (Local / Development Environment Only)
-- Note: Real production lists for universities and syndicate branches will be provided as dedicated migrations later.
-- The real bar branch list will also be provided in a dedicated migration later.
-- DO NOT edit applied migrations to change lookup data.

-- SAMPLE: Universities (Egypt) - DEV ONLY
insert into public.universities (name_ar, name_en, governorate_id)
values
  ('جامعة القاهرة', 'Cairo University', (select id from public.governorates where name_en = 'Cairo')),
  ('جامعة عين شمس', 'Ain Shams University', (select id from public.governorates where name_en = 'Cairo')),
  ('جامعة الإسكندرية', 'Alexandria University', (select id from public.governorates where name_en = 'Alexandria')),
  ('جامعة المنصورة', 'Mansoura University', (select id from public.governorates where name_en = 'Dakahlia')),
  ('جامعة أسيوط', 'Assiut University', (select id from public.governorates where name_en = 'Asyut'))
on conflict (name_ar, governorate_id) do nothing;

-- SAMPLE: Syndicate Branches (Egypt) - DEV ONLY
insert into public.syndicate_branches (name_ar, name_en)
values
  ('نقابة صيادلة القاهرة', 'Cairo Pharmacists Syndicate'),
  ('نقابة صيادلة الجيزة', 'Giza Pharmacists Syndicate'),
  ('نقابة صيادلة الإسكندرية', 'Alexandria Pharmacists Syndicate'),
  ('نقابة صيادلة الدقهلية', 'Dakahlia Pharmacists Syndicate'),
  ('نقابة صيادلة أسيوط', 'Assiut Pharmacists Syndicate')
on conflict (name_ar) do nothing;

-- SAMPLE: Bar Branches (Egypt) - DEV ONLY
insert into public.bar_branches (name_ar, name_en)
values
  ('نقابة محامي القاهرة', 'Cairo Bar Association'),
  ('نقابة محامي الجيزة', 'Giza Bar Association'),
  ('نقابة محامي الإسكندرية', 'Alexandria Bar Association')
on conflict (name_ar) do nothing;
