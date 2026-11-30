-- Pharmacy universities seed. Idempotent and safe to run after the
-- governorates seed because the governorate is resolved by its stable name.
with pharmacy_universities(name_ar, name_en, governorate_en) as (
  values
    ('جامعة القاهرة', 'Cairo University', 'Cairo'),
    ('جامعة عين شمس', 'Ain Shams University', 'Cairo'),
    ('جامعة الأزهر', 'Al-Azhar University', 'Cairo'),
    ('جامعة حلوان', 'Helwan University', 'Cairo'),
    ('جامعة المستقبل في مصر', 'Future University in Egypt', 'Cairo'),
    ('الجامعة البريطانية في مصر', 'The British University in Egypt', 'Cairo'),
    ('جامعة مصر الدولية', 'Misr International University', 'Cairo'),
    ('جامعة بدر بالقاهرة', 'Badr University in Cairo', 'Cairo'),
    ('جامعة مصر للعلوم والتكنولوجيا', 'Misr University for Science and Technology', 'Giza'),
    ('جامعة أكتوبر للعلوم الحديثة والآداب', 'October University for Modern Sciences and Arts', 'Giza'),
    ('جامعة أكتوبر 6', 'October 6 University', 'Giza'),
    ('جامعة الأهرام الكندية', 'Ahram Canadian University', 'Giza'),
    ('جامعة نيو جيزة', 'New Giza University', 'Giza'),
    ('جامعة أسيوط', 'Assiut University', 'Asyut'),
    ('جامعة بدر بأسيوط', 'Badr University in Assiut', 'Asyut'),
    ('جامعة الإسكندرية', 'Alexandria University', 'Alexandria'),
    ('جامعة فاروس بالإسكندرية', 'Pharos University in Alexandria', 'Alexandria'),
    ('جامعة طنطا', 'Tanta University', 'Gharbia'),
    ('جامعة المنصورة', 'Mansoura University', 'Dakahlia'),
    ('جامعة الدلتا للعلوم والتكنولوجيا', 'Delta University for Science and Technology', 'Dakahlia'),
    ('جامعة الزقازيق', 'Zagazig University', 'Sharkia'),
    ('جامعة المنيا', 'Minia University', 'Minya'),
    ('جامعة دراية', 'Deraya University', 'Minya'),
    ('جامعة المنوفية', 'Menoufia University', 'Monufia'),
    ('جامعة قناة السويس', 'Suez Canal University', 'Ismailia'),
    ('جامعة جنوب الوادي', 'South Valley University', 'Qena'),
    ('جامعة بني سويف', 'Beni Suef University', 'Beni Suef'),
    ('جامعة النهضة', 'Nahda University', 'Beni Suef'),
    ('جامعة الفيوم', 'Fayoum University', 'Faiyum'),
    ('جامعة كفر الشيخ', 'Kafrelsheikh University', 'Kafr El Sheikh'),
    ('جامعة سوهاج', 'Sohag University', 'Sohag'),
    ('جامعة بورسعيد', 'Port Said University', 'Port Said'),
    ('جامعة دمنهور', 'Damanhour University', 'Beheira'),
    ('جامعة حورس', 'Horus University', 'Damietta'),
    ('جامعة الملك سلمان الدولية', 'King Salman International University', 'South Sinai'),
    ('جامعة الجلالة', 'Galala University', 'Suez'),
    ('جامعة العلمين الدولية', 'Alamein International University', 'Matrouh'),
    ('جامعة المنصورة الجديدة', 'New Mansoura University', 'Dakahlia')
)
insert into public.universities (name_ar, name_en, governorate_id)
select p.name_ar, p.name_en, g.id
from pharmacy_universities p
join public.governorates g on g.name_en = p.governorate_en
on conflict (name_ar, governorate_id) do update
set name_en = excluded.name_en, is_active = true;
