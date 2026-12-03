import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/catalog/egypt_locations.dart';

void main() {
  test('lists all 27 governorates with unique ids and national-ID codes', () {
    final governorates = EgyptLocations.governorates;
    expect(governorates, hasLength(27));
    expect(governorates.map((g) => g.id).toSet(), hasLength(27));
    expect(governorates.map((g) => g.nationalIdCode).toSet(), hasLength(27));
    for (final governorate in governorates) {
      expect(governorate.nameAr, isNotEmpty);
      expect(governorate.nameEn, isNotEmpty);
      expect(governorate.cities, isNotEmpty, reason: governorate.id);
    }
  });

  test('city ids are unique inside each governorate', () {
    for (final governorate in EgyptLocations.governorates) {
      final ids = governorate.cities.map((c) => c.id).toList();
      expect(ids.toSet(), hasLength(ids.length), reason: governorate.id);
    }
  });

  test('looks up governorates, cities and national-ID codes', () {
    expect(EgyptLocations.governorate('giza')?.nationalIdCode, '21');
    expect(EgyptLocations.city('cairo', 'nasr_city')?.nameAr, 'مدينة نصر');
    expect(EgyptLocations.byNationalIdCode('02')?.id, 'alexandria');
    expect(EgyptLocations.districtsOf('cairo', 'nasr_city'), isEmpty);
    expect(EgyptLocations.citiesOf('unknown'), isEmpty);
  });

  test('RegistrationCatalog keeps its flat API and stored ids', () {
    expect(RegistrationCatalog.governorates, hasLength(27));
    final cairo = RegistrationCatalog.areasFor('cairo');
    expect(cairo.first.id, 'cairo_city');
    expect(cairo.last.id, RegistrationCatalog.other.id);
    expect(
      RegistrationCatalog.areaLabel('cairo', 'nasr_city', false),
      'Nasr City',
    );
    expect(RegistrationCatalog.governorateLabel('luxor', true), 'الأقصر');
  });
}
