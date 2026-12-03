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

  /// Cloudinary unsigned upload preset. No API secret is ever shipped.
  /// Pass both values with `--dart-define` at build time.
  static const String cloudinaryCloudName = String.fromEnvironment(
    'WASL_CLOUDINARY_CLOUD_NAME',
    defaultValue: 'g77q8had',
  );
  static const String cloudinaryUploadPreset = String.fromEnvironment(
    'WASL_CLOUDINARY_UPLOAD_PRESET',
    defaultValue: 'g77q8had',
  );

  static bool get cloudinaryConfigured =>
      cloudinaryCloudName.isNotEmpty && cloudinaryUploadPreset.isNotEmpty;
}
