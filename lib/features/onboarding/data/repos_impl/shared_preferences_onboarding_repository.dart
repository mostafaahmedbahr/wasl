import 'package:shared_preferences/shared_preferences.dart';

import '../repos/onboarding_repository.dart';

/// Persists the onboarding flag on the device.
final class SharedPreferencesOnboardingRepository
    implements OnboardingRepository {
  SharedPreferencesOnboardingRepository(this._preferences);

  static const _completedKey = 'wasl_onboarding_completed_v1';

  final SharedPreferences _preferences;

  static Future<SharedPreferencesOnboardingRepository> create() async =>
      SharedPreferencesOnboardingRepository(
        await SharedPreferences.getInstance(),
      );

  @override
  Future<bool> isCompleted() async =>
      _preferences.getBool(_completedKey) ?? false;

  @override
  Future<void> complete() => _preferences.setBool(_completedKey, true);
}
