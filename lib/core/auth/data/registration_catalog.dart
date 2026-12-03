import 'package:wasl/core/catalog/egypt_locations.dart';

/// Closed lists used by the sign-up and case forms.
///
/// Locations come from the structured `EgyptLocations` catalog in
/// `core/catalog`; this class keeps the flat `CatalogOption` API that the
/// dropdowns already use.
class CatalogOption {
  const CatalogOption(this.id, this.ar, this.en);

  final String id;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

abstract final class RegistrationCatalog {
  static const CatalogOption other = CatalogOption('other', 'أخرى', 'Other');

  /// Governorates, derived from the structured [EgyptLocations] catalog.
  static final List<CatalogOption> governorates = List.unmodifiable([
    for (final governorate in EgyptLocations.governorates)
      CatalogOption(governorate.id, governorate.nameAr, governorate.nameEn),
  ]);

  /// City/center options grouped by governorate, each list ending with
  /// [other]. Derived from [EgyptLocations]; ids are unchanged.
  static final Map<String, List<CatalogOption>> areasByGovernorate =
      Map.unmodifiable({
        for (final governorate in EgyptLocations.governorates)
          governorate.id: List<CatalogOption>.unmodifiable([
            for (final city in governorate.cities)
              CatalogOption(city.id, city.nameAr, city.nameEn),
            other,
          ]),
      });

  /// Localized governorate label for a stored ID.
  static String governorateLabel(String? id, bool isArabic) =>
      _labelFor(governorates, id, isArabic);

  /// Localized city/center label for a stored ID within its governorate.
  static String areaLabel(
    String? governorateId,
    String? areaId,
    bool isArabic,
  ) => _labelFor(areasFor(governorateId), areaId, isArabic);

  static List<CatalogOption> areasFor(String? governorateId) =>
      areasByGovernorate[governorateId] ?? const <CatalogOption>[];

  /// Localized donation-interest label for a stored ID.
  static String aidTypeLabel(String? id, bool isArabic) =>
      _labelFor(aidTypes, id, isArabic);

  /// Localized bank label for a stored ID.
  static String bankLabel(String? id, bool isArabic) =>
      _labelFor(banks, id, isArabic);

  static const List<CatalogOption> banks = <CatalogOption>[
    CatalogOption('national', 'البنك الأهلي المصري', 'National Bank of Egypt'),
    CatalogOption('misr', 'بنك مصر', 'Bank of Egypt'),
    CatalogOption('cairo', 'بنك القاهرة', 'Bank of Cairo'),
    CatalogOption(
      'cib',
      'البنك التجاري الدولي (CIB)',
      'Commercial International Bank',
    ),
    CatalogOption('alexandria', 'بنك الإسكندرية', 'Bank of Alexandria'),
    CatalogOption('faisal', 'بنك فيصل الإسلامي', 'Faisal Islamic Bank'),
    CatalogOption('baraka', 'بنك البركة', 'Al Baraka Bank'),
    CatalogOption('arab_african', 'البنك العربي الأفريقي', 'Arab African Bank'),
    CatalogOption(
      'export_development',
      'البنك المصري لتنمية الصادرات',
      'Export Development Bank',
    ),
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

  static String _labelFor(
    List<CatalogOption> options,
    String? id,
    bool isArabic,
  ) {
    for (final option in options) {
      if (option.id == id) return option.label(isArabic);
    }
    return '';
  }
}
