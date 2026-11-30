/// Build-time configuration for WASL.
///
/// Firebase is opt-in per build:
///   flutter run --dart-define=WASL_USE_FIREBASE=true
/// Without the flag the app uses deterministic in-memory repositories so the
/// UI and business rules can be exercised before a Firebase project exists.
abstract final class AppConfig {
  static const String appName = 'WASL – وصل';
  static const String tagline = 'معاً... نصل للخير';
  static const bool useFirebase = bool.fromEnvironment('WASL_USE_FIREBASE');
}
