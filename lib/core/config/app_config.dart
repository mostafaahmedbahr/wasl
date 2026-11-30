/// Build-time app identity. Brand values come from the WASL visual identity.
abstract final class AppConfig {
  static const String appName = 'WASL – وصل';
  static const String tagline = 'معاً... نصل للخير';

  /// Demo mode is the default. Pass `--dart-define=WASL_USE_FIREBASE=true`
  /// to use real Firebase Auth; feature data remains local.
  static const bool useFirebase =
      bool.fromEnvironment('WASL_USE_FIREBASE', defaultValue: false);
}
