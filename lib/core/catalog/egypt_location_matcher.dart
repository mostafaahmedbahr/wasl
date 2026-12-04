import 'package:wasl/core/catalog/egypt_locations.dart';

/// Governorate/city ids matched from free-text place names, as returned by a
/// platform reverse geocoder ("Cairo Governorate", "محافظة الجيزة", …).
class EgyptPlaceMatch {
  const EgyptPlaceMatch({this.governorateId, this.cityId});

  final String? governorateId;
  final String? cityId;

  bool get isEmpty => governorateId == null;
}

/// Best-effort matching of geocoder names to [EgyptLocations] ids.
///
/// Names are compared after normalization (case, Arabic letter variants,
/// "governorate"/"محافظة"/"markaz"/"مركز"/"al-" noise). A miss is normal:
/// the user then picks from the dropdowns as before.
abstract final class EgyptLocationMatcher {
  /// [governorateNames] are tried in order (e.g. administrativeArea first);
  /// [cityNames] are then matched inside the found governorate.
  static EgyptPlaceMatch match({
    required List<String?> governorateNames,
    List<String?> cityNames = const <String?>[],
  }) {
    final governorate = _firstMatch(
      EgyptLocations.governorates,
      governorateNames,
      (g) => [g.nameAr, g.nameEn],
    );
    if (governorate == null) return const EgyptPlaceMatch();

    final city = _firstMatch(
      governorate.cities,
      cityNames,
      (c) => [c.nameAr, c.nameEn],
    );
    return EgyptPlaceMatch(governorateId: governorate.id, cityId: city?.id);
  }

  static T? _firstMatch<T>(
    List<T> options,
    List<String?> names,
    List<String> Function(T) labelsOf,
  ) {
    for (final raw in names) {
      final name = normalize(raw ?? '');
      if (name.isEmpty) continue;
      // Exact first, then containment either way (e.g. "Nasr City" vs
      // "Madinet Nasr" will miss; "6th of October City" vs "6th of October"
      // hits).
      for (final option in options) {
        if (labelsOf(option).any((label) => normalize(label) == name)) {
          return option;
        }
      }
      for (final option in options) {
        final hit = labelsOf(option)
            .map(normalize)
            .any(
              (label) =>
                  label.length >= 3 &&
                  (name.contains(label) || label.contains(name)),
            );
        if (hit) return option;
      }
    }
    return null;
  }

  static final RegExp _noise = RegExp(
    r'\b(governorate|gouvernorat|province|markaz|center|centre|qism|city|'
    r'district)\b',
  );
  static final RegExp _arabicNoise = RegExp(r'(محافظة|مركز|قسم|مدينة|حي)\s*');
  static final RegExp _article = RegExp(r'\b(al|el)[\s-]+');
  static final RegExp _arabicArticle = RegExp(r'(^|\s)ال');
  static final RegExp _punctuation = RegExp(r'''[\-_'’.,،()]''');
  static final RegExp _spaces = RegExp(r'\s+');

  static String normalize(String value) {
    var text = value.toLowerCase().trim();
    text = text
        .replaceAll(RegExp('[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
    text = text
        .replaceAll(_arabicNoise, ' ')
        .replaceAll(_noise, ' ')
        .replaceAll(_punctuation, ' ')
        .replaceAll(_article, '')
        .replaceAll(_arabicArticle, r'$1');
    return text.replaceAll(_spaces, ' ').trim();
  }
}
