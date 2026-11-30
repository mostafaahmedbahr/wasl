/// Build-time app identity. Brand values come from the WASL visual identity.
abstract final class AppConfig {
  static const String appName = 'WASL – وصل';
  static const String tagline = 'معاً... نصل للخير';

  /// Demo mode is the default. Pass `--dart-define=WASL_USE_FIREBASE=true`
  /// to use real Firebase Auth; feature data remains local.
  static const bool useFirebase =
      bool.fromEnvironment('WASL_USE_FIREBASE', defaultValue: false);

  /// Cloudinary unsigned upload preset. Never put an API secret in the app.
  /// Pass both values with --dart-define when building.
  static const String cloudinaryCloudName = String.fromEnvironment(
    'WASL_CLOUDINARY_CLOUD_NAME',
    defaultValue: '',
  );
  static const String cloudinaryUploadPreset = String.fromEnvironment(
    'WASL_CLOUDINARY_UPLOAD_PRESET',
    defaultValue: '',
  );

  static bool get cloudinaryConfigured =>
      cloudinaryCloudName.isNotEmpty && cloudinaryUploadPreset.isNotEmpty;
}
