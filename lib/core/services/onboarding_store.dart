import 'package:shared_preferences/shared_preferences.dart';

/// Remembers on the device that the intro slides were seen, so they show
/// only on the first launch.
abstract interface class OnboardingStore {
  Future<bool> isSeen();
  Future<void> markSeen();
}

class SharedPreferencesOnboardingStore implements OnboardingStore {
  const SharedPreferencesOnboardingStore();

  static const String _key = 'onboarding_seen_v1';

  @override
  Future<bool> isSeen() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_key) ?? false;
    } catch (_) {
      // Storage unavailable: showing the intro again is the safe fallback.
      return false;
    }
  }

  @override
  Future<void> markSeen() async {
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, true);
    } catch (_) {
      // Not fatal; the intro shows again next launch.
    }
  }
}

/// In-memory store for tests.
class MemoryOnboardingStore implements OnboardingStore {
  MemoryOnboardingStore({this.seen = false});

  bool seen;

  @override
  Future<bool> isSeen() async => seen;

  @override
  Future<void> markSeen() async => seen = true;
}
