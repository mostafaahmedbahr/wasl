import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:wasl/core/notifications/data/models/app_notification.dart';

/// What the device remembers per account: the notification history and the
/// keys of every event already seen, so a restart never repeats an alert.
class StoredNotifications {
  const StoredNotifications({
    this.items = const <AppNotification>[],
    this.knownKeys = const <String>{},
    this.seededFeeds = const <String>{},
  });

  /// Newest first.
  final List<AppNotification> items;
  final Set<String> knownKeys;

  /// Feeds whose first snapshot was already taken as "old news".
  final Set<String> seededFeeds;
}

abstract interface class NotificationStore {
  Future<StoredNotifications> load(String uid);
  Future<void> save(String uid, StoredNotifications data);
}

class SharedPreferencesNotificationStore implements NotificationStore {
  const SharedPreferencesNotificationStore();

  static const int maxItems = 60;
  static const int maxKeys = 600;

  static String _key(String uid) => 'notifications_v1_$uid';

  @override
  Future<StoredNotifications> load(String uid) async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key(uid));
      if (raw == null) return const StoredNotifications();
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return StoredNotifications(
        items: [
          for (final item in (map['items'] as List? ?? const []))
            ?AppNotification.fromJson(item),
        ],
        knownKeys: {...(map['known'] as List? ?? const []).whereType<String>()},
        seededFeeds: {
          ...(map['seeded'] as List? ?? const []).whereType<String>(),
        },
      );
    } catch (_) {
      // Corrupt or unavailable storage: start fresh rather than crash.
      return const StoredNotifications();
    }
  }

  @override
  Future<void> save(String uid, StoredNotifications data) async {
    final known = data.knownKeys.toList();
    try {
      await (await SharedPreferences.getInstance()).setString(
        _key(uid),
        jsonEncode({
          'items': [
            for (final item in data.items.take(maxItems)) item.toJson(),
          ],
          'known': known.length > maxKeys
              ? known.sublist(known.length - maxKeys)
              : known,
          'seeded': data.seededFeeds.toList(),
        }),
      );
    } catch (_) {
      // Not fatal: the worst case is an alert shown again.
    }
  }
}

/// In-memory store for tests.
class MemoryNotificationStore implements NotificationStore {
  final Map<String, StoredNotifications> data = {};

  @override
  Future<StoredNotifications> load(String uid) async =>
      data[uid] ?? const StoredNotifications();

  @override
  Future<void> save(String uid, StoredNotifications value) async =>
      data[uid] = value;
}
