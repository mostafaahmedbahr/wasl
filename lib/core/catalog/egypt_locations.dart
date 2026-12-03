import 'package:flutter/foundation.dart';

part 'egypt_locations_data.dart';

/// Level-3 place inside a city / markaz (حي، قرية، شياخة).
@immutable
class EgyptDistrict {
  const EgyptDistrict({
    required this.id,
    required this.nameAr,
    required this.nameEn,
  });

  final String id;
  final String nameAr;
  final String nameEn;

  String label(bool isArabic) => isArabic ? nameAr : nameEn;
}

/// Level-2 place: a city, markaz or major urban area of a governorate.
@immutable
class EgyptCity {
  const EgyptCity({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    this.districts = const <EgyptDistrict>[],
  });

  final String id;
  final String nameAr;
  final String nameEn;

  /// Empty until the district level is imported from an official dataset.
  final List<EgyptDistrict> districts;

  String label(bool isArabic) => isArabic ? nameAr : nameEn;
}

/// Level-1 place: one of Egypt's 27 governorates.
@immutable
class EgyptGovernorate {
  const EgyptGovernorate({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.nationalIdCode,
    required this.cities,
  });

  final String id;
  final String nameAr;
  final String nameEn;

  /// Two-digit governorate code embedded at positions 8–9 of the national ID.
  final String nationalIdCode;

  final List<EgyptCity> cities;

  String label(bool isArabic) => isArabic ? nameAr : nameEn;
}

/// Structured Egypt location catalog: governorate → city/markaz → district.
///
/// Ids are stable and stored in Firestore, so entries may be added but never
/// renamed. See `egypt_locations_data.dart` for the data-completeness note.
abstract final class EgyptLocations {
  static const List<EgyptGovernorate> governorates = _governorates;

  /// National-ID code for people born outside Egypt.
  static const String bornAbroadCode = '88';

  static EgyptGovernorate? governorate(String? id) {
    for (final governorate in governorates) {
      if (governorate.id == id) return governorate;
    }
    return null;
  }

  static List<EgyptCity> citiesOf(String? governorateId) =>
      governorate(governorateId)?.cities ?? const <EgyptCity>[];

  static EgyptCity? city(String? governorateId, String? cityId) {
    for (final city in citiesOf(governorateId)) {
      if (city.id == cityId) return city;
    }
    return null;
  }

  static List<EgyptDistrict> districtsOf(
    String? governorateId,
    String? cityId,
  ) => city(governorateId, cityId)?.districts ?? const <EgyptDistrict>[];

  /// Governorate whose national-ID code matches [code], if any.
  static EgyptGovernorate? byNationalIdCode(String code) {
    for (final governorate in governorates) {
      if (governorate.nationalIdCode == code) return governorate;
    }
    return null;
  }
}
