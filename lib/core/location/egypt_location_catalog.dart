class EgyptLocationOption {
  const EgyptLocationOption({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    this.children = const [],
  });

  final String code;
  final String nameAr;
  final String nameEn;
  final List<EgyptLocationOption> children;

  String localizedName(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;
}

abstract final class EgyptLocationCatalog {
  static List<EgyptLocationOption> centersFor(int governorateId) =>
      _centers[governorateId] ?? const [];

  static EgyptLocationOption? center(int governorateId, String? code) =>
      centersFor(governorateId).where((item) => item.code == code).firstOrNull;

  static final Map<int, List<EgyptLocationOption>> _centers = _parse(_data);

  static Map<int, List<EgyptLocationOption>> _parse(String source) {
    final result = <int, List<EgyptLocationOption>>{};
    for (final line in source.trim().split('\n')) {
      final fields = line.split('|');
      final governorateId = int.parse(fields[0]);
      final children = fields.length < 5 || fields[4].isEmpty
          ? const <EgyptLocationOption>[]
          : fields[4]
                .split('~')
                .map((child) {
                  final values = child.split('^');
                  return EgyptLocationOption(
                    code: values[0],
                    nameAr: values[1],
                    nameEn: values[2],
                  );
                })
                .toList(growable: false);
      result
          .putIfAbsent(governorateId, () => [])
          .add(
            EgyptLocationOption(
              code: fields[1],
              nameAr: fields[2],
              nameEn: fields[3],
              children: children,
            ),
          );
    }
    return result;
  }

  // governorate|center code|Arabic|English|area code^Arabic^English~...
  static const _data = '''
1|cairo|القاهرة|Cairo|nasr_city^مدينة نصر^Nasr City~heliopolis^مصر الجديدة^Heliopolis~maadi^المعادي^Maadi~new_cairo^القاهرة الجديدة^New Cairo~shubra^شبرا^Shubra
2|giza|الجيزة|Giza|dokki^الدقي^Dokki~mohandessin^المهندسين^Mohandessin~haram^الهرم^Haram~faisal^فيصل^Faisal
2|october|السادس من أكتوبر|6th of October|hosary^الحصري^El Hosary~sheikh_zayed^الشيخ زايد^Sheikh Zayed~hadayek_october^حدائق أكتوبر^Hadayek October
3|alexandria|الإسكندرية|Alexandria|montaza^المنتزه^Montaza~sidi_gaber^سيدي جابر^Sidi Gaber~smouha^سموحة^Smouha~agami^العجمي^Agami~borg_el_arab^برج العرب^Borg El Arab
4|mansoura|المنصورة|Mansoura|toriel^توريل^Toriel~gedila^جديلة^Gedila~talkha^طلخا^Talkha
4|mit_ghamr|ميت غمر|Mit Ghamr|
4|belqas|بلقاس|Belqas|
4|dekernes|دكرنس|Dekernes|
5|hurghada|الغردقة|Hurghada|
5|safaga|سفاجا|Safaga|
5|qusair|القصير|El Quseir|
6|damanhour|دمنهور|Damanhour|
6|kafr_el_dawar|كفر الدوار|Kafr El Dawar|
6|rashid|رشيد|Rashid|
6|wadi_el_natrun|وادي النطرون|Wadi El Natrun|
7|faiyum|الفيوم|Faiyum|
7|senures|سنورس|Senures|
7|itsa|إطسا|Itsa|
7|tamiya|طامية|Tamiya|
8|tanta|طنطا|Tanta|
8|mahalla|المحلة الكبرى|El Mahalla El Kubra|
8|kafr_el_zayat|كفر الزيات|Kafr El Zayat|
8|zefta|زفتى|Zefta|
9|ismailia|الإسماعيلية|Ismailia|
9|fayed|فايد|Fayed|
9|tal_el_kebir|التل الكبير|El Tal El Kebir|
10|shebin_el_kom|شبين الكوم|Shebin El Kom|
10|menouf|منوف|Menouf|
10|ashmoun|أشمون|Ashmoun|
10|sadat|السادات|Sadat City|
11|minya|المنيا|Minya|
11|mallawi|ملوي|Mallawi|
11|samalut|سمالوط|Samalut|
11|beni_mazar|بني مزار|Beni Mazar|
12|banha|بنها|Banha|
12|shubra_el_kheima|شبرا الخيمة|Shubra El Kheima|
12|qalyub|قليوب|Qalyub|
12|khanka|الخانكة|El Khanka|
13|kharga|الخارجة|Kharga|
13|dakhla|الداخلة|Dakhla|
13|farafra|الفرافرة|Farafra|
14|suez|السويس|Suez|arbaeen^الأربعين^Arbaeen~faisal^فيصل^Faisal~ataqa^عتاقة^Ataqa
15|aswan|أسوان|Aswan|
15|kom_ombo|كوم أمبو|Kom Ombo|
15|edfu|إدفو|Edfu|
15|daraw|دراو|Daraw|
16|asyut|أسيوط|Asyut|
16|dairut|ديروط|Dairut|
16|manfalut|منفلوط|Manfalut|
16|abnoub|أبنوب|Abnoub|
17|beni_suef|بني سويف|Beni Suef|
17|biba|ببا|Biba|
17|el_wasta|الواسطى|El Wasta|
17|nasser|ناصر|Nasser|
18|port_said|بورسعيد|Port Said|port_fouad^بورفؤاد^Port Fouad~el_arab^العرب^El Arab~el_zohour^الزهور^El Zohour
19|damietta|دمياط|Damietta|
19|new_damietta|دمياط الجديدة|New Damietta|
19|ras_el_bar|رأس البر|Ras El Bar|
19|faraskur|فارسكور|Faraskur|
20|zagazig|الزقازيق|Zagazig|
20|belbeis|بلبيس|Belbeis|
20|tenth_ramadan|العاشر من رمضان|10th of Ramadan|
20|minya_el_qamh|منيا القمح|Minya El Qamh|
21|sharm_el_sheikh|شرم الشيخ|Sharm El Sheikh|
21|tor|الطور|El Tor|
21|dahab|دهب|Dahab|
21|ras_sudr|رأس سدر|Ras Sudr|
22|kafr_el_sheikh|كفر الشيخ|Kafr El Sheikh|
22|desouk|دسوق|Desouk|
22|baltim|بلطيم|Baltim|
22|sidi_salem|سيدي سالم|Sidi Salem|
23|marsa_matrouh|مرسى مطروح|Marsa Matrouh|
23|alamein|العلمين|Alamein|
23|siwa|سيوة|Siwa|
23|dabaa|الضبعة|El Dabaa|
24|luxor|الأقصر|Luxor|
24|esna|إسنا|Esna|
24|armant|أرمنت|Armant|
25|qena|قنا|Qena|
25|nag_hammadi|نجع حمادي|Nag Hammadi|
25|qous|قوص|Qous|
25|deshna|دشنا|Deshna|
26|arish|العريش|Arish|
26|bir_el_abd|بئر العبد|Bir El Abd|
26|sheikh_zuweid|الشيخ زويد|Sheikh Zuweid|
27|sohag|سوهاج|Sohag|
27|akhmim|أخميم|Akhmim|
27|girga|جرجا|Girga|
27|tahta|طهطا|Tahta|
''';
}
