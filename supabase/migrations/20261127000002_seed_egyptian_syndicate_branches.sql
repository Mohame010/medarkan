-- Seed the pharmacist sub-syndicate branches for all Egyptian governorates.
-- The operation is idempotent so it can safely be applied to an existing project.
insert into public.syndicate_branches (name_ar, name_en, is_active)
values
  ('نقابة صيادلة القاهرة', 'Pharmacists Syndicate - Cairo', true),
  ('نقابة صيادلة الجيزة', 'Pharmacists Syndicate - Giza', true),
  ('نقابة صيادلة الإسكندرية', 'Pharmacists Syndicate - Alexandria', true),
  ('نقابة صيادلة الدقهلية', 'Pharmacists Syndicate - Dakahlia', true),
  ('نقابة صيادلة البحر الأحمر', 'Pharmacists Syndicate - Red Sea', true),
  ('نقابة صيادلة البحيرة', 'Pharmacists Syndicate - Beheira', true),
  ('نقابة صيادلة الفيوم', 'Pharmacists Syndicate - Faiyum', true),
  ('نقابة صيادلة الغربية', 'Pharmacists Syndicate - Gharbia', true),
  ('نقابة صيادلة الإسماعيلية', 'Pharmacists Syndicate - Ismailia', true),
  ('نقابة صيادلة المنوفية', 'Pharmacists Syndicate - Monufia', true),
  ('نقابة صيادلة المنيا', 'Pharmacists Syndicate - Minya', true),
  ('نقابة صيادلة القليوبية', 'Pharmacists Syndicate - Qalyubia', true),
  ('نقابة صيادلة الوادي الجديد', 'Pharmacists Syndicate - New Valley', true),
  ('نقابة صيادلة السويس', 'Pharmacists Syndicate - Suez', true),
  ('نقابة صيادلة أسوان', 'Pharmacists Syndicate - Aswan', true),
  ('نقابة صيادلة أسيوط', 'Pharmacists Syndicate - Asyut', true),
  ('نقابة صيادلة بني سويف', 'Pharmacists Syndicate - Beni Suef', true),
  ('نقابة صيادلة بورسعيد', 'Pharmacists Syndicate - Port Said', true),
  ('نقابة صيادلة دمياط', 'Pharmacists Syndicate - Damietta', true),
  ('نقابة صيادلة الشرقية', 'Pharmacists Syndicate - Sharkia', true),
  ('نقابة صيادلة جنوب سيناء', 'Pharmacists Syndicate - South Sinai', true),
  ('نقابة صيادلة كفر الشيخ', 'Pharmacists Syndicate - Kafr El Sheikh', true),
  ('نقابة صيادلة مطروح', 'Pharmacists Syndicate - Matrouh', true),
  ('نقابة صيادلة الأقصر', 'Pharmacists Syndicate - Luxor', true),
  ('نقابة صيادلة قنا', 'Pharmacists Syndicate - Qena', true),
  ('نقابة صيادلة شمال سيناء', 'Pharmacists Syndicate - North Sinai', true),
  ('نقابة صيادلة سوهاج', 'Pharmacists Syndicate - Sohag', true)
on conflict (name_ar) do update
set name_en = excluded.name_en,
    is_active = true;
