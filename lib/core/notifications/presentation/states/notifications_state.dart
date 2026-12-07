import 'package:flutter/foundation.dart';

import 'package:wasl/core/notifications/data/models/app_notification.dart';

@immutable
class NotificationsState {
  const NotificationsState({
    this.items = const <AppNotification>[],
    this.pendingDonations = 0,
    this.fresh = const <AppNotification>[],
    this.freshSerial = 0,
    this.completedCaseIds = const <String>{},
  });

  /// Newest first.
  final List<AppNotification> items;

  /// Donations waiting for the charity's review (the tab badge).
  final int pendingDonations;

  /// Notifications that just arrived, to raise as system alerts once.
  final List<AppNotification> fresh;

  /// Grows with every batch of [fresh] notifications.
  final int freshSerial;

  /// Donor: cases they gave to whose aid was delivered (closed as
  /// completed).
  final Set<String> completedCaseIds;

  int get unreadCount => items.where((item) => !item.read).length;

  NotificationsState copyWith({
    List<AppNotification>? items,
    int? pendingDonations,
    List<AppNotification>? fresh,
    int? freshSerial,
    Set<String>? completedCaseIds,
  }) => NotificationsState(
    items: items ?? this.items,
    pendingDonations: pendingDonations ?? this.pendingDonations,
    fresh: fresh ?? this.fresh,
    freshSerial: freshSerial ?? this.freshSerial,
    completedCaseIds: completedCaseIds ?? this.completedCaseIds,
  );
}
