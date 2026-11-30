-- Server-backed Egyptian administrative locations used by job and urgent
-- request forms. Custom values remain supported by the application.

create table public.egypt_centers (
  code text primary key check (code ~ '^[a-z0-9_]{2,60}$'),
  governorate_id smallint not null references public.governorates(id),
  name_ar text not null,
  name_en text not null,
  sort_order smallint not null default 0,
  is_active boolean not null default true,
  unique (governorate_id, name_ar),
  unique (governorate_id, name_en)
);

create table public.egypt_areas (
  code text primary key check (code ~ '^[a-z0-9_]{2,60}$'),
  center_code text not null references public.egypt_centers(code) on delete cascade,
  name_ar text not null,
  name_en text not null,
  sort_order smallint not null default 0,
  is_active boolean not null default true,
  unique (center_code, name_ar),
  unique (center_code, name_en)
);

create index egypt_centers_governorate_idx
  on public.egypt_centers(governorate_id, sort_order);
create index egypt_areas_center_idx
  on public.egypt_areas(center_code, sort_order);

alter table public.egypt_centers enable row level security;
alter table public.egypt_areas enable row level security;
revoke all on public.egypt_centers, public.egypt_areas from public, anon, authenticated;
grant select on public.egypt_centers, public.egypt_areas to anon, authenticated;
create policy egypt_centers_read_active on public.egypt_centers
  for select to anon, authenticated using (is_active);
create policy egypt_areas_read_active on public.egypt_areas
  for select to anon, authenticated using (is_active);

insert into public.egypt_centers(code,governorate_id,name_ar,name_en,sort_order) values
-- Cairo
('cairo',1,'القاهرة','Cairo',1),('nasr_city',1,'مدينة نصر','Nasr City',2),
('heliopolis',1,'مصر الجديدة','Heliopolis',3),('maadi',1,'المعادي','Maadi',4),
('new_cairo',1,'القاهرة الجديدة','New Cairo',5),('shubra_cairo',1,'شبرا','Shubra',6),
('ain_shams',1,'عين شمس','Ain Shams',7),('mokattam',1,'المقطم','Mokattam',8),
('helwan',1,'حلوان','Helwan',9),('badr',1,'بدر','Badr',10),
('shorouk',1,'الشروق','El Shorouk',11),('obour',1,'العبور','El Obour',12),
-- Giza
('giza',2,'الجيزة','Giza',1),('dokki',2,'الدقي','Dokki',2),
('agouza',2,'العجوزة','Agouza',3),('haram',2,'الهرم','Haram',4),
('october',2,'السادس من أكتوبر','6th of October',5),
('sheikh_zayed',2,'الشيخ زايد','Sheikh Zayed',6),
('hawamdeya',2,'الحوامدية','Hawamdeya',7),('badrasheen',2,'البدرشين','Badrasheen',8),
('ayat',2,'العياط','El Ayat',9),('saff',2,'الصف','El Saff',10),
('atfih',2,'أطفيح','Atfih',11),('kerdasa',2,'كرداسة','Kerdasa',12),
('oseem',2,'أوسيم','Oseem',13),('manshiyet_qanater',2,'منشأة القناطر','Manshiyet El Qanater',14),
-- Alexandria
('alexandria',3,'الإسكندرية','Alexandria',1),('montaza',3,'المنتزه','Montaza',2),
('east_alexandria',3,'شرق الإسكندرية','East Alexandria',3),
('central_alexandria',3,'وسط الإسكندرية','Central Alexandria',4),
('west_alexandria',3,'غرب الإسكندرية','West Alexandria',5),
('agami',3,'العجمي','Agami',6),('amreya',3,'العامرية','Amreya',7),
('borg_el_arab',3,'برج العرب','Borg El Arab',8),
-- Dakahlia
('mansoura',4,'المنصورة','Mansoura',1),('talkha',4,'طلخا','Talkha',2),
('mit_ghamr',4,'ميت غمر','Mit Ghamr',3),('belqas',4,'بلقاس','Belqas',4),
('dekernes',4,'دكرنس','Dekernes',5),('aga',4,'أجا','Aga',6),
('sinbillawin',4,'السنبلاوين','El Sinbillawin',7),('sherbin',4,'شربين','Sherbin',8),
('manzala',4,'المنزلة','El Manzala',9),('matariya_dakahlia',4,'المطرية','El Matariya',10),
('gamasa',4,'جمصة','Gamasa',11),('minyat_nasr',4,'منية النصر','Minyat El Nasr',12),
('nabroh',4,'نبروه','Nabroh',13),('temay_el_amdid',4,'تمي الأمديد','Temay El Amdid',14),
-- Red Sea
('hurghada',5,'الغردقة','Hurghada',1),('ras_ghareb',5,'رأس غارب','Ras Ghareb',2),
('safaga',5,'سفاجا','Safaga',3),('qusair',5,'القصير','El Quseir',4),
('marsa_alam',5,'مرسى علم','Marsa Alam',5),('shalateen',5,'الشلاتين','Shalateen',6),
('halaib',5,'حلايب','Halaib',7),
-- Beheira
('damanhour',6,'دمنهور','Damanhour',1),('kafr_el_dawar',6,'كفر الدوار','Kafr El Dawar',2),
('rashid',6,'رشيد','Rashid',3),('edku',6,'إدكو','Edku',4),
('abu_hummus',6,'أبو حمص','Abu Hummus',5),('abu_el_matamir',6,'أبو المطامير','Abu El Matamir',6),
('delengat',6,'الدلنجات','El Delengat',7),('kom_hamada',6,'كوم حمادة','Kom Hamada',8),
('itay_el_barud',6,'إيتاي البارود','Itay El Barud',9),('shubrakhit',6,'شبراخيت','Shubrakhit',10),
('rahmaniya',6,'الرحمانية','El Rahmaniya',11),('mahmoudiya',6,'المحمودية','El Mahmoudiya',12),
('hosh_issa',6,'حوش عيسى','Hosh Issa',13),('wadi_el_natrun',6,'وادي النطرون','Wadi El Natrun',14),
('nubariya',6,'النوبارية','El Nubariya',15),
-- Faiyum
('faiyum',7,'الفيوم','Faiyum',1),('senures',7,'سنورس','Senures',2),
('itsa',7,'إطسا','Itsa',3),('tamiya',7,'طامية','Tamiya',4),
('youssef_el_seddik',7,'يوسف الصديق','Youssef El Seddik',5),('ibshaway',7,'إبشواي','Ibshaway',6),
-- Gharbia
('tanta',8,'طنطا','Tanta',1),('mahalla',8,'المحلة الكبرى','El Mahalla El Kubra',2),
('kafr_el_zayat',8,'كفر الزيات','Kafr El Zayat',3),('zefta',8,'زفتى','Zefta',4),
('samanoud',8,'سمنود','Samanoud',5),('basyoun',8,'بسيون','Basyoun',6),
('qutur',8,'قطور','Qutur',7),('santa',8,'السنطة','El Santa',8),
-- Ismailia
('ismailia',9,'الإسماعيلية','Ismailia',1),('fayed',9,'فايد','Fayed',2),
('tal_el_kebir',9,'التل الكبير','El Tal El Kebir',3),('qasasin',9,'القصاصين','El Qassasin',4),
('abu_suweir',9,'أبو صوير','Abu Suweir',5),('qantra_west',9,'القنطرة غرب','El Qantara West',6),
('qantra_east',9,'القنطرة شرق','El Qantara East',7),
-- Monufia
('shebin_el_kom',10,'شبين الكوم','Shebin El Kom',1),('menouf',10,'منوف','Menouf',2),
('ashmoun',10,'أشمون','Ashmoun',3),('sadat',10,'السادات','Sadat City',4),
('quesna',10,'قويسنا','Quesna',5),('berket_el_sabaa',10,'بركة السبع','Berket El Sabaa',6),
('tala',10,'تلا','Tala',7),('shohadaa',10,'الشهداء','El Shohadaa',8),
('bagour',10,'الباجور','El Bagour',9),
-- Minya
('minya',11,'المنيا','Minya',1),('mallawi',11,'ملوي','Mallawi',2),
('samalut',11,'سمالوط','Samalut',3),('beni_mazar',11,'بني مزار','Beni Mazar',4),
('maghagha',11,'مغاغة','Maghagha',5),('adwa',11,'العدوة','El Adwa',6),
('matay',11,'مطاي','Matay',7),('abu_qurqas',11,'أبو قرقاص','Abu Qurqas',8),
('deir_mawas',11,'دير مواس','Deir Mawas',9),
-- Qalyubia
('banha',12,'بنها','Banha',1),('shubra_el_kheima',12,'شبرا الخيمة','Shubra El Kheima',2),
('qalyub',12,'قليوب','Qalyub',3),('khanka',12,'الخانكة','El Khanka',4),
('qaha',12,'قها','Qaha',5),('toukh',12,'طوخ','Toukh',6),
('kafr_shukr',12,'كفر شكر','Kafr Shukr',7),('shebin_qanater',12,'شبين القناطر','Shebin El Qanater',8),
('khusus',12,'الخصوص','El Khusus',9),('qanater_khayreya',12,'القناطر الخيرية','El Qanater El Khayreya',10),
-- New Valley
('kharga',13,'الخارجة','Kharga',1),('dakhla',13,'الداخلة','Dakhla',2),
('farafra',13,'الفرافرة','Farafra',3),('paris',13,'باريس','Paris',4),
('balat',13,'بلاط','Balat',5),
-- Suez
('suez',14,'السويس','Suez',1),('arbaeen',14,'الأربعين','Arbaeen',2),
('faisal_suez',14,'فيصل','Faisal',3),('ataqa',14,'عتاقة','Ataqa',4),
('ganayen',14,'الجناين','El Ganayen',5),
-- Aswan
('aswan',15,'أسوان','Aswan',1),('kom_ombo',15,'كوم أمبو','Kom Ombo',2),
('edfu',15,'إدفو','Edfu',3),('daraw',15,'دراو','Daraw',4),
('nasr_el_nuba',15,'نصر النوبة','Nasr El Nuba',5),('abu_simbel',15,'أبو سمبل','Abu Simbel',6),
('kalabsha',15,'كلابشة','Kalabsha',7),('new_aswan',15,'أسوان الجديدة','New Aswan',8),
-- Asyut
('asyut',16,'أسيوط','Asyut',1),('dairut',16,'ديروط','Dairut',2),
('manfalut',16,'منفلوط','Manfalut',3),('abnoub',16,'أبنوب','Abnoub',4),
('qusiyah',16,'القوصية','El Qusiya',5),('fateh',16,'الفتح','El Fateh',6),
('sahel_selim',16,'ساحل سليم','Sahel Selim',7),('badari',16,'البداري','El Badari',8),
('sidfa',16,'صدفا','Sidfa',9),('ghanayem',16,'الغنايم','El Ghanayem',10),
('abu_tig',16,'أبو تيج','Abu Tig',11),
-- Beni Suef
('beni_suef',17,'بني سويف','Beni Suef',1),('biba',17,'ببا','Biba',2),
('el_wasta',17,'الواسطى','El Wasta',3),('nasser',17,'ناصر','Nasser',4),
('ihnasia',17,'إهناسيا','Ihnasia',5),('sumusta',17,'سمسطا','Sumusta',6),
('fashn',17,'الفشن','El Fashn',7),('new_beni_suef',17,'بني سويف الجديدة','New Beni Suef',8),
-- Port Said
('port_said',18,'بورسعيد','Port Said',1),('port_fouad',18,'بورفؤاد','Port Fouad',2),
('arab_port_said',18,'العرب','El Arab',3),('zohour_port_said',18,'الزهور','El Zohour',4),
('manakh',18,'المناخ','El Manakh',5),('dawahy',18,'الضواحي','El Dawahy',6),
('ganoub_port_said',18,'الجنوب','El Ganoub',7),('sharq_port_said',18,'شرق بورسعيد','East Port Said',8),
-- Damietta
('damietta',19,'دمياط','Damietta',1),('new_damietta',19,'دمياط الجديدة','New Damietta',2),
('ras_el_bar',19,'رأس البر','Ras El Bar',3),('faraskur',19,'فارسكور','Faraskur',4),
('zarqa',19,'الزرقا','El Zarqa',5),('kafr_saad',19,'كفر سعد','Kafr Saad',6),
('kafr_el_bateekh',19,'كفر البطيخ','Kafr El Bateekh',7),('mit_abughalib',19,'ميت أبو غالب','Mit Abu Ghalib',8),
-- Sharqia
('zagazig',20,'الزقازيق','Zagazig',1),('belbeis',20,'بلبيس','Belbeis',2),
('tenth_ramadan',20,'العاشر من رمضان','10th of Ramadan',3),('minya_el_qamh',20,'منيا القمح','Minya El Qamh',4),
('abu_hammad',20,'أبو حماد','Abu Hammad',5),('abu_kebir',20,'أبو كبير','Abu Kebir',6),
('faqus',20,'فاقوس','Faqus',7),('husseiniya',20,'الحسينية','El Husseiniya',8),
('kafr_saqr',20,'كفر صقر','Kafr Saqr',9),('awlad_saqr',20,'أولاد صقر','Awlad Saqr',10),
('diyarb_negm',20,'ديرب نجم','Diyarb Negm',11),('ibrahimiya',20,'الإبراهيمية','El Ibrahimiya',12),
('mashtoul',20,'مشتول السوق','Mashtoul El Souq',13),('qanayat',20,'القنايات','El Qanayat',14),
('hehya',20,'ههيا','Hehya',15),('qurayn',20,'القرين','El Qurayn',16),
-- South Sinai
('sharm_el_sheikh',21,'شرم الشيخ','Sharm El Sheikh',1),('tor',21,'الطور','El Tor',2),
('dahab',21,'دهب','Dahab',3),('ras_sudr',21,'رأس سدر','Ras Sudr',4),
('nuweiba',21,'نويبع','Nuweiba',5),('taba',21,'طابا','Taba',6),
('saint_catherine',21,'سانت كاترين','Saint Catherine',7),('abu_redis',21,'أبو رديس','Abu Redis',8),
('abu_zenima',21,'أبو زنيمة','Abu Zenima',9),
-- Kafr El Sheikh
('kafr_el_sheikh',22,'كفر الشيخ','Kafr El Sheikh',1),('desouk',22,'دسوق','Desouk',2),
('baltim',22,'بلطيم','Baltim',3),('sidi_salem',22,'سيدي سالم','Sidi Salem',4),
('fuwa',22,'فوه','Fuwa',5),('motobas',22,'مطوبس','Motobas',6),
('qallin',22,'قلين','Qallin',7),('riyadh_kafr',22,'الرياض','El Riyadh',8),
('hamoul',22,'الحامول','El Hamoul',9),('bila',22,'بيلا','Bila',10),
('burullus',22,'البرلس','El Burullus',11),
-- Matrouh
('marsa_matrouh',23,'مرسى مطروح','Marsa Matrouh',1),('alamein',23,'العلمين','El Alamein',2),
('siwa',23,'سيوة','Siwa',3),('dabaa',23,'الضبعة','El Dabaa',4),
('hamam',23,'الحمام','El Hamam',5),('salloum',23,'السلوم','El Salloum',6),
('sidi_barrani',23,'سيدي براني','Sidi Barrani',7),('nagila',23,'النجيلة','El Negila',8),
-- Luxor
('luxor',24,'الأقصر','Luxor',1),('esna',24,'إسنا','Esna',2),
('armant',24,'أرمنت','Armant',3),('qurna',24,'القرنة','El Qurna',4),
('toud',24,'الطود','El Toud',5),('bayadiya',24,'البياضية','El Bayadiya',6),
('zeiniya',24,'الزينية','El Zeiniya',7),
-- Qena
('qena',25,'قنا','Qena',1),('nag_hammadi',25,'نجع حمادي','Nag Hammadi',2),
('qous',25,'قوص','Qous',3),('deshna',25,'دشنا','Deshna',4),
('abu_tesht',25,'أبو تشت','Abu Tesht',5),('farshout',25,'فرشوط','Farshout',6),
('naqada',25,'نقادة','Naqada',7),('waqf',25,'الوقف','El Waqf',8),
('qift',25,'قفط','Qift',9),
-- North Sinai
('arish',26,'العريش','Arish',1),('bir_el_abd',26,'بئر العبد','Bir El Abd',2),
('sheikh_zuweid',26,'الشيخ زويد','Sheikh Zuweid',3),('rafah',26,'رفح','Rafah',4),
('hasana',26,'الحسنة','El Hasana',5),('nakhl',26,'نخل','Nakhl',6),
-- Sohag
('sohag',27,'سوهاج','Sohag',1),('akhmim',27,'أخميم','Akhmim',2),
('girga',27,'جرجا','Girga',3),('tahta',27,'طهطا','Tahta',4),
('tima',27,'طما','Tima',5),('maragha',27,'المراغة','El Maragha',6),
('baliana',27,'البلينا','El Balyana',7),('dar_el_salam',27,'دار السلام','Dar El Salam',8),
('saqulta',27,'ساقلتة','Saqalta',9),('monshaa',27,'المنشأة','El Monshaa',10),
('juhayna',27,'جهينة','Juhayna',11),('asirate',27,'العسيرات','El Usayrat',12);

-- Well-known neighborhoods for the largest cities.
insert into public.egypt_areas(code,center_code,name_ar,name_en,sort_order) values
('cairo_downtown','cairo','وسط البلد','Downtown',1),('cairo_zamalek','cairo','الزمالك','Zamalek',2),
('nasr_city_1','nasr_city','الحي الأول','First District',1),('nasr_city_6','nasr_city','الحي السادس','Sixth District',2),
('nasr_city_7','nasr_city','الحي السابع','Seventh District',3),('nasr_city_8','nasr_city','الحي الثامن','Eighth District',4),
('heliopolis_korba','heliopolis','الكوربة','Korba',1),('heliopolis_roxy','heliopolis','روكسي','Roxy',2),
('maadi_sarayat','maadi','سرايات المعادي','Maadi Sarayat',1),('maadi_zahraa','maadi','زهراء المعادي','Zahraa El Maadi',2),
('new_cairo_1','new_cairo','التجمع الأول','First Settlement',1),('new_cairo_5','new_cairo','التجمع الخامس','Fifth Settlement',2),
('giza_dokki','giza','الدقي','Dokki',1),('giza_mohandessin','giza','المهندسين','Mohandessin',2),
('giza_faisal','giza','فيصل','Faisal',3),('giza_haram','giza','الهرم','Haram',4),
('october_hosary','october','الحصري','El Hosary',1),('october_hadayek','october','حدائق أكتوبر','Hadayek October',2),
('alex_smouha','alexandria','سموحة','Smouha',1),('alex_sidi_gaber','alexandria','سيدي جابر','Sidi Gaber',2),
('alex_miami','alexandria','ميامي','Miami',3),('alex_mandara','alexandria','المندرة','El Mandara',4),
('mansoura_toriel','mansoura','توريل','Toriel',1),('mansoura_gedila','mansoura','جديلة','Gedila',2),
('hurghada_dahar','hurghada','الدهار','El Dahar',1),('hurghada_sakkala','hurghada','السقالة','El Sakkala',2),
('suez_city','suez','حي السويس','Suez District',1),
('port_said_city','port_said','حي الشرق','El Sharq',1),
('ismailia_city','ismailia','حي أول','First District',1),
('luxor_city','luxor','وسط الأقصر','Central Luxor',1);

-- A center-level fallback keeps every center usable while custom areas remain
-- available for villages and neighborhoods not yet in the catalog.
insert into public.egypt_areas(code,center_code,name_ar,name_en,sort_order)
select c.code || '_main', c.code, c.name_ar, c.name_en, 999
from public.egypt_centers c
where not exists (
  select 1 from public.egypt_areas a where a.center_code = c.code
);

alter table public.pharmacies
  add column center_code text references public.egypt_centers(code),
  add column area_code text references public.egypt_areas(code);

grant select(center_code,area_code) on public.pharmacies to authenticated;

create function private.infer_pharmacy_admin_location()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  select c.code into new.center_code
  from public.egypt_centers c
  where c.governorate_id = new.governorate_id
    and (new.address ilike '%' || c.name_ar || '%'
      or new.address ilike '%' || c.name_en || '%')
  order by greatest(char_length(c.name_ar),char_length(c.name_en)) desc
  limit 1;

  select a.code into new.area_code
  from public.egypt_areas a
  where a.center_code = new.center_code
    and (new.address ilike '%' || a.name_ar || '%'
      or new.address ilike '%' || a.name_en || '%')
  order by greatest(char_length(a.name_ar),char_length(a.name_en)) desc
  limit 1;

  if new.area_code is null then
    select a.code into new.area_code
    from public.egypt_areas a
    where a.center_code = new.center_code
    order by a.sort_order desc
    limit 1;
  end if;
  return new;
end;
$$;

revoke all on function private.infer_pharmacy_admin_location()
  from public, anon, authenticated;

create trigger infer_pharmacy_admin_location
before insert or update of address,governorate_id on public.pharmacies
for each row execute function private.infer_pharmacy_admin_location();

-- Backfill locations that can be identified safely from existing free text.
update public.pharmacies set address = address;
