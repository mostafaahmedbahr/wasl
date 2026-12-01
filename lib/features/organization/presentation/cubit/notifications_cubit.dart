import 'package:flutter_bloc/flutter_bloc.dart';

import '../states/notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit() : super(const NotificationsState());

  void filterChanged(String filter) => emit(state.copyWith(filter: filter));

  void markRead(String id) => emit(
        state.copyWith(
          items: state.items
              .map((item) => item.id == id ? item.copyWith(read: true) : item)
              .toList(),
        ),
      );

  void markAllRead() => emit(
        state.copyWith(items: state.items.map((item) => item.copyWith(read: true)).toList()),
      );
}
