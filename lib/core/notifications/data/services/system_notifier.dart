import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:wasl/core/config/app_config.dart';

/// Shows an alert in the phone's notification shade.
///
/// Most alerts are raised by the app itself from its live Firestore
/// listeners: they arrive while the app is open or still alive in the
/// background. "Aid delivered" also comes as an FCM push sent by the
/// charity's app (see `CaseCompletionPush`), which reaches a closed app.
abstract interface class SystemNotifier {
  /// Asks for the notification permission once (Android 13+, iOS).
  Future<void> requestPermission();

  /// With a [tag] (Android), the alert replaces an FCM push carrying the
  /// same tag instead of showing a second copy.
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? tag,
  });
}

class LocalSystemNotifier implements SystemNotifier {
  LocalSystemNotifier();

  static const String _channelId = AppConfig.notificationChannelId;
  static const String _channelName = 'WASL';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Future<bool>? _ready;

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<bool> _init() => _ready ??= () async {
    try {
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      // Created up front: FCM pushes arriving while the app is closed use
      // this channel too (see AndroidManifest default channel).
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              _channelId,
              _channelName,
              importance: Importance.high,
            ),
          );
      return true;
    } catch (error) {
      if (kDebugMode) debugPrint('notifications.init: $error');
      return false;
    }
  }();

  @override
  Future<void> requestPermission() async {
    if (!_supported || !await _init()) return;
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (error) {
      if (kDebugMode) debugPrint('notifications.permission: $error');
    }
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? tag,
  }) async {
    if (!_supported || !await _init()) return;
    try {
      await _plugin.show(
        // FCM shows its notifications with id 0 and the tag.
        tag == null ? id : 0,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            importance: Importance.high,
            priority: Priority.high,
            tag: tag,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    } catch (error) {
      // An alert that cannot be shown is not worth breaking the app for;
      // the in-app center still lists it.
      if (kDebugMode) debugPrint('notifications.show: $error');
    }
  }
}

/// Silent notifier for tests and unsupported platforms.
class NoopSystemNotifier implements SystemNotifier {
  const NoopSystemNotifier();

  @override
  Future<void> requestPermission() async {}

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? tag,
  }) async {}
}
