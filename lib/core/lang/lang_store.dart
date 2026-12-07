import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the chosen app language on the device.
abstract interface class LangStore {
  /// The saved locale, or `null` when none was chosen yet.
  Future<Locale?> load();
  Future<void> save(Locale locale);
}

class SharedPreferencesLangStore implements LangStore {
  const SharedPreferencesLangStore();

  static const String _key = 'app_language_v1';

  @override
  Future<Locale?> load() async {
    try {
      final code = (await SharedPreferences.getInstance()).getString(_key);
      return code == null ? null : Locale(code);
    } catch (_) {
      // Storage unavailable: fall back to the default language.
      return null;
    }
  }

  @override
  Future<void> save(Locale locale) async {
    try {
      await (await SharedPreferences.getInstance()).setString(
        _key,
        locale.languageCode,
      );
    } catch (_) {
      // Not fatal; the default language shows next launch.
    }
  }
}
