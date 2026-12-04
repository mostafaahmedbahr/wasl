import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Shows an alert in the phone's notification shade.
///
/// There is no push server (no Cloud Functions), so alerts are raised by the
/// app itself from its live Firestore listeners: they arrive while the app
/// is open or still alive in the background, not after the system has
/// closed it.
abstract interface class SystemNotifier {
  /// Asks for the notification permission once (Android 13+, iOS).
  Future<void> requestPermission();

  Future<void> show({
    required int id,
    required String title,
    required String body,
  });
}

class LocalSystemNotifier implements SystemNotifier {
  LocalSystemNotifier();

  static const String _channelId = 'wasl_activity';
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
  }) async {
    if (!_supported || !await _init()) return;
    try {
      await _plugin.show(
        id,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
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
  }) async {}
}
