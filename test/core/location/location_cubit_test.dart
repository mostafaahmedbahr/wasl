import 'package:flutter_test/flutter_test.dart';

import 'package:wasl/core/catalog/egypt_location_matcher.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/location/data/models/device_location.dart';
import 'package:wasl/core/location/presentation/cubit/location_cubit.dart';
import 'package:wasl/core/location/presentation/states/location_state.dart';

import '../../support/auth_test_harness.dart';

void main() {
  group('LocationCubit', () {
    test('loads then exposes the located place', () async {
      const place = DeviceLocation(
        latitude: 30.05,
        longitude: 31.33,
        address: 'شارع عباس العقاد، مدينة نصر، القاهرة',
        governorateId: 'cairo',
      );
      final cubit = LocationCubit(FakeLocationRepository(location: place));
      final states = <LocationState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.locate(isArabic: true);

      expect(states.first.isLoading, isTrue);
      expect(cubit.state.status, LocationStatus.success);
      expect(cubit.state.location, same(place));
      await sub.cancel();
      await cubit.close();
    });

    test('denied forever offers app settings', () async {
      final repository = FakeLocationRepository(
        error: const LocationFailure('location_permission_denied_forever'),
      );
      final cubit = LocationCubit(repository);

      await cubit.locate(isArabic: true);

      expect(cubit.state.status, LocationStatus.failure);
      expect(cubit.state.needsAppSettings, isTrue);
      await cubit.openSettings();
      expect(repository.appSettingsOpened, 1);
      expect(repository.locationSettingsOpened, 0);

      cubit.clearError();
      expect(cubit.state.errorCode, isNull);
      await cubit.close();
    });

    test('service off opens the location settings', () async {
      final repository = FakeLocationRepository(
        error: const LocationFailure('location_service_disabled'),
      );
      final cubit = LocationCubit(repository);

      await cubit.locate(isArabic: false);
      await cubit.openSettings();

      expect(cubit.state.needsLocationSettings, isTrue);
      expect(repository.locationSettingsOpened, 1);
      await cubit.close();
    });

    test('a plain denial keeps no settings shortcut', () async {
      final cubit = LocationCubit(
        FakeLocationRepository(
          error: const LocationFailure('location_permission_denied'),
        ),
      );
      await cubit.locate(isArabic: true);

      expect(cubit.state.errorCode, 'location_permission_denied');
      expect(cubit.state.needsAppSettings, isFalse);
      expect(cubit.state.needsLocationSettings, isFalse);
      await cubit.close();
    });
  });

  group('EgyptLocationMatcher', () {
    test('matches geocoder governorate names in Arabic and English', () {
      expect(
        EgyptLocationMatcher.match(
          governorateNames: ['Cairo Governorate'],
        ).governorateId,
        'cairo',
      );
      expect(
        EgyptLocationMatcher.match(
          governorateNames: ['محافظة الجيزة'],
        ).governorateId,
        'giza',
      );
      expect(
        EgyptLocationMatcher.match(
          governorateNames: ['Al Sharqia Governorate'],
        ).governorateId,
        'sharqia',
      );
    });

    test('returns no match for unknown places', () {
      expect(
        EgyptLocationMatcher.match(governorateNames: ['Riyadh', null]).isEmpty,
        isTrue,
      );
    });
  });
}
