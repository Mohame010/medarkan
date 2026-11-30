-- Seed: public.governorates
-- Purpose: All 27 Egyptian governorates in Arabic and English.
-- Idempotent: on conflict do nothing.

insert into public.governorates (name_ar, name_en)
values
  ('القاهرة', 'Cairo'),
  ('الجيزة', 'Giza'),
  ('الإسكندرية', 'Alexandria'),
  ('الدقهلية', 'Dakahlia'),
  ('البحر الأحمر', 'Red Sea'),
  ('البحيرة', 'Beheira'),
  ('الفيوم', 'Faiyum'),
  ('الغربية', 'Gharbia'),
  ('الإسماعيلية', 'Ismailia'),
  ('المنوفية', 'Monufia'),
  ('المنيا', 'Minya'),
  ('القليوبية', 'Qalyubia'),
  ('الوادي الجديد', 'New Valley'),
  ('السويس', 'Suez'),
  ('أسوان', 'Aswan'),
  ('أسيوط', 'Asyut'),
  ('بني سويف', 'Beni Suef'),
  ('بورسعيد', 'Port Said'),
  ('دمياط', 'Damietta'),
  ('الشرقية', 'Sharkia'),
  ('جنوب سيناء', 'South Sinai'),
  ('كفر الشيخ', 'Kafr El Sheikh'),
  ('مطروح', 'Matrouh'),
  ('الأقصر', 'Luxor'),
  ('قنا', 'Qena'),
  ('شمال سيناء', 'North Sinai'),
  ('سوهاج', 'Sohag')
on conflict (name_ar) do nothing;
