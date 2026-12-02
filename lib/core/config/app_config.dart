/// Build-time app identity. Brand values come from the WASL visual identity.
abstract final class AppConfig {
  static const String appName = 'WASL – وصل';
  static const String tagline = 'معاً... نصل للخير';

  /// Firebase Auth is the default. Pass `--dart-define=WASL_USE_FIREBASE=false`
  /// to fall back to the local demo accounts (useful for UI tests).
  static const bool useFirebase =
      bool.fromEnvironment('WASL_USE_FIREBASE', defaultValue: true);

  /// Cloudinary unsigned upload preset. Never put an API secret in the app.
  /// Pass both values with --dart-define when building.
  static const String cloudinaryCloudName = String.fromEnvironment(
    'WASL_CLOUDINARY_CLOUD_NAME',
    defaultValue: 'g77q8had',
  );
  static const String cloudinaryUploadPreset = String.fromEnvironment(
    'WASL_CLOUDINARY_UPLOAD_PRESET',
    defaultValue: 'wasl_images',
  );

  static bool get cloudinaryConfigured =>
      cloudinaryCloudName.isNotEmpty && cloudinaryUploadPreset.isNotEmpty;
}
