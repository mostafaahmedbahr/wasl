/// Identity and timing constants that describe the application itself.
abstract final class AppConfig {
  static const String appName = 'WASL – وصل';
  static const String appNameAr = 'وصل';
  static const String appNameEn = 'WASL';
  static const String taglineAr = 'معاً... نصل للخير';
  static const String taglineEn = 'Together we reach good';
  static const String version = '1.0.0';

  /// Total time the brand intro stays on screen before the next screen loads.
  static const Duration splashDuration = Duration(milliseconds: 2400);
}
