import '../../../shared/presentation/data/demo_catalog.dart';
import '../../../shared/presentation/models/app_notification.dart';

class NotificationsState {
  const NotificationsState({
    this.filter = 'all',
    this.items = DemoCatalog.notifications,
  });

  final String filter;
  final List<AppNotification> items;

  List<AppNotification> get visible =>
      filter == 'unread' ? items.where((item) => !item.read).toList() : items;
  int get unreadCount => items.where((item) => !item.read).length;

  NotificationsState copyWith({
    String? filter,
    List<AppNotification>? items,
  }) =>
      NotificationsState(filter: filter ?? this.filter, items: items ?? this.items);
}
