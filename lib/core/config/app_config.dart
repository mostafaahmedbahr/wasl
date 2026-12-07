/// Identity and timing constants that describe the application itself.
abstract final class AppConfig {
  static const String appName = 'WASL – وصل';
  static const String appNameAr = 'وصل';
  static const String appNameEn = 'WASL';
  static const String taglineAr = 'معاً... نصل للخير';
  static const String taglineEn = 'Together we reach good';
  static const String version = '1.0.0';

  /// Hosted privacy policy; the same link is listed on Google Play.
  static const String privacyPolicyUrl =
      'https://www.freeprivacypolicy.com/live/51082f56-a3a6-4024-ac07-346a9c1749c3';

  /// Total time the brand intro stays on screen before the next screen loads.
  static const Duration splashDuration = Duration(milliseconds: 2400);

  /// Cloudinary unsigned upload preset. No API secret is ever shipped.
  /// Pass both values with `--dart-define` at build time.
  static const String cloudinaryCloudName = String.fromEnvironment(
    'WASL_CLOUDINARY_CLOUD_NAME',
    defaultValue: '',
  );
  static const String cloudinaryUploadPreset = String.fromEnvironment(
    'WASL_CLOUDINARY_UPLOAD_PRESET',
    defaultValue: '',
  );

  /// App-level pepper for hashing national IDs on the client.
  ///
  /// Stopgap only: see `NationalIdHasher`. Pass it with
  /// `--dart-define=WASL_ID_PEPPER=...`; the real pepper must live in a Cloud
  /// Function's secret store, never in the app.
  static const String nationalIdPepper = String.fromEnvironment(
    'WASL_ID_PEPPER',
    defaultValue: '',
  );

  /// FCM service account JSON, base64-encoded, for the "aid delivered"
  /// push. It must be a **send-only** account (role "Firebase Cloud
  /// Messaging API Admin" and nothing else): it ships inside the app. Pass
  /// it with `--dart-define=WASL_FCM_SERVICE_ACCOUNT=...`; empty = no push.
  static const String fcmServiceAccount = String.fromEnvironment(
    'WASL_FCM_SERVICE_ACCOUNT',
    defaultValue: '',
  );

  /// Android channel for every alert (local and FCM).
  static const String notificationChannelId = 'wasl_activity';

  static bool get cloudinaryConfigured =>
      cloudinaryCloudName.isNotEmpty && cloudinaryUploadPreset.isNotEmpty;
}
