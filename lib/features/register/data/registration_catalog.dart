/// Closed lists used by the sign-up form. Free-text location input is not
/// allowed (REG-2); aid interests come from the configured `aidTypes` (REG-7).
class CatalogOption {
  const CatalogOption(this.id, this.ar, this.en);

  final String id;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

class RegistrationCatalog {
  const RegistrationCatalog._();

  static const other = CatalogOption('other', 'أخرى', 'Other');

  static const List<CatalogOption> governorates = <CatalogOption>[
    CatalogOption('cairo', 'القاهرة', 'Cairo'),
    CatalogOption('giza', 'الجيزة', 'Giza'),
    CatalogOption('qalyubia', 'القليوبية', 'Qalyubia'),
    CatalogOption('alexandria', 'الإسكندرية', 'Alexandria'),
    CatalogOption('beheira', 'البحيرة', 'Beheira'),
    CatalogOption('menoufia', 'المنوفية', 'Menoufia'),
    CatalogOption('gharbia', 'الغربية', 'Gharbia'),
    CatalogOption('dakahliya', 'الدقهلية', 'Dakahlia'),
    CatalogOption('sharqia', 'الشرقية', 'Sharqia'),
    CatalogOption('damietta', 'دمياط', 'Damietta'),
    CatalogOption('port_said', 'بورسعيد', 'Port Said'),
    CatalogOption('ismailia', 'الإسماعيلية', 'Ismailia'),
    CatalogOption('suez', 'السويس', 'Suez'),
    CatalogOption('minya', 'المنيا', 'Minya'),
    CatalogOption('beni_suef', 'بني سويف', 'Beni Suef'),
    CatalogOption('fayoum', 'الفيوم', 'Fayoum'),
    CatalogOption('assyut', 'أسيوط', 'Assiut'),
    CatalogOption('sohag', 'سوهاج', 'Sohag'),
    CatalogOption('qena', 'قنا', 'Qena'),
    CatalogOption('luxor', 'الأقصر', 'Luxor'),
    CatalogOption('aswan', 'أسوان', 'Aswan'),
    CatalogOption('red_sea', 'البحر الأحمر', 'Red Sea'),
    CatalogOption('new_valley', 'الوادي الجديد', 'New Valley'),
    CatalogOption('matrouh', 'مطروح', 'Matrouh'),
    CatalogOption('north_sinai', 'شمال سيناء', 'North Sinai'),
    CatalogOption('south_sinai', 'جنوب سيناء', 'South Sinai'),
    CatalogOption('kafr_el_sheikh', 'كفر الشيخ', 'Kafr El Sheikh'),
  ];

  static const Map<String, List<CatalogOption>> areasByGovernorate =
      <String, List<CatalogOption>>{
    'cairo': [
      CatalogOption('nasr_city', 'مدينة نصر', 'Nasr City'),
      CatalogOption('maadi', 'المعادي', 'Maadi'),
      CatalogOption('shubra', 'شبرا', 'Shubra'),
      other,
    ],
    'giza': [
      CatalogOption('giza_center', 'الجيزة', 'Giza City'),
      CatalogOption('6th_october', '6 أكتوبر', '6th of October'),
      CatalogOption('faisal', 'الفيصل', 'Faisal'),
      other,
    ],
    'qalyubia': [
      CatalogOption('banha', 'بنها', 'Banha'),
      CatalogOption('qalyub', 'قليوب', 'Qalyub'),
      other,
    ],
    'alexandria': [
      CatalogOption('alex_center', 'وسط الإسكندرية', 'Alexandria Center'),
      CatalogOption('smouha', 'سموحة', 'Smouha'),
      other,
    ],
    'beheira': [
      CatalogOption('damanhur', 'دمنهور', 'Damanhur'),
      other,
    ],
    'menoufia': [
      CatalogOption('shebin_el_kom', 'شبين الكوم', 'Shebin El Kom'),
      other,
    ],
    'gharbia': [
      CatalogOption('tanta', 'طنطا', 'Tanta'),
      other,
    ],
    'dakahliya': [
      CatalogOption('mansoura', 'المنصورة', 'Mansoura'),
      other,
    ],
    'sharqia': [
      CatalogOption('zagazig', 'الزقازيق', 'Zagazig'),
      other,
    ],
    'damietta': [
      CatalogOption('damietta_city', 'دمياط', 'Damietta City'),
      other,
    ],
    'port_said': [
      CatalogOption('port_said_city', 'بورسعيد', 'Port Said City'),
      other,
    ],
    'ismailia': [
      CatalogOption('ismailia_city', 'الإسماعيلية', 'Ismailia City'),
      other,
    ],
    'suez': [
      CatalogOption('suez_city', 'السويس', 'Suez City'),
      other,
    ],
    'minya': [
      CatalogOption('minya_city', 'المنيا', 'Minya City'),
      other,
    ],
    'beni_suef': [
      CatalogOption('beni_suef_city', 'بني سويف', 'Beni Suef City'),
      other,
    ],
    'fayoum': [
      CatalogOption('fayoum_city', 'الفيوم', 'Fayoum City'),
      other,
    ],
    'assyut': [
      CatalogOption('assyut_city', 'أسيوط', 'Assiut City'),
      other,
    ],
    'sohag': [
      CatalogOption('sohag_city', 'سوهاج', 'Sohag City'),
      other,
    ],
    'qena': [
      CatalogOption('qena_city', 'قنا', 'Qena City'),
      other,
    ],
    'luxor': [
      CatalogOption('luxor_city', 'الأقصر', 'Luxor City'),
      other,
    ],
    'aswan': [
      CatalogOption('aswan_city', 'أسوان', 'Aswan City'),
      other,
    ],
    'red_sea': [
      CatalogOption('hurghada', 'الغردقة', 'Hurghada'),
      other,
    ],
    'new_valley': [
      CatalogOption('kharga', 'الخارجة', 'Kharga'),
      other,
    ],
    'matrouh': [
      CatalogOption('matrouh_city', 'مطروح', 'Matrouh City'),
      other,
    ],
    'north_sinai': [
      CatalogOption('el_arish', 'العريش', 'El Arish'),
      other,
    ],
    'south_sinai': [
      CatalogOption('sharm_el_sheikh', 'شرم الشيخ', 'Sharm El Sheikh'),
      other,
    ],
    'kafr_el_sheikh': [
      CatalogOption('kafr_el_sheikh_city', 'كفر الشيخ', 'Kafr El Sheikh City'),
      other,
    ],
  };

  /// Closed bank list for charity donation details (no free-text bank name).
  static const List<CatalogOption> banks = <CatalogOption>[
    CatalogOption('national', 'البنك الأهلي المصري', 'National Bank of Egypt'),
    CatalogOption('misr', 'بنك مصر', 'Bank of Egypt'),
    CatalogOption('cairo', 'بنك القاهرة', 'Bank of Cairo'),
    CatalogOption('cib', 'البنك التجاري الدولي (CIB)', 'Commercial Bank of Egypt'),
    CatalogOption('alexandria', 'بنك الإسكندرية', 'Bank of Alexandria'),
    CatalogOption('faisal', 'بنك فيصل الإسلامي', 'Faisal Islamic Bank'),
    CatalogOption('baraka', 'بنك البركة', 'Al Baraka Bank'),
    CatalogOption('arab_african', 'البنك العربي الأفريقي', 'Arab African Bank'),
    CatalogOption('export_development', 'البنك المصري لتنمية الصادرات', 'Export Development Bank'),
    CatalogOption('qatar', 'بنك قطر الوطني', 'Qatar National Bank'),
    other,
  ];

  static const List<CatalogOption> aidTypes = <CatalogOption>[
    CatalogOption('financial', 'مالية', 'Financial'),
    CatalogOption('food', 'غذائية', 'Food'),
    CatalogOption('medical', 'علاج وأدوية', 'Medical'),
    CatalogOption('education', 'تعليم', 'Education'),
    CatalogOption('rent', 'إيجار وسكن', 'Rent and housing'),
    CatalogOption('appliances', 'أجهزة منزلية', 'Home appliances'),
    CatalogOption('clothing', 'ملابس', 'Clothing'),
    CatalogOption('emergency', 'طارئة', 'Emergency'),
    other,
  ];

  static CatalogOption? findGovernorate(String? id) => governorates.cast<CatalogOption?>().firstWhere(
        (option) => option?.id == id,
        orElse: () => null,
      );

  static CatalogOption? findArea(String governorateId, String? areaId) =>
      (areasByGovernorate[governorateId] ?? const <CatalogOption>[])
          .cast<CatalogOption?>()
          .firstWhere(
            (option) => option?.id == areaId,
            orElse: () => null,
          );

  static String labelFor(List<CatalogOption> options, String? id, bool isArabic) =>
      options.cast<CatalogOption?>().firstWhere(
            (option) => option?.id == id,
            orElse: () => null,
          )?.label(isArabic) ??
      '';
}
