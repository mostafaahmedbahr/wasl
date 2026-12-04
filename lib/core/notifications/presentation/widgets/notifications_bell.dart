import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/notifications_strings.dart';
import 'package:wasl/core/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:wasl/core/notifications/presentation/states/notifications_state.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Bell with the unread count, for screen headers. Renders a plain bell
/// when no [NotificationsCubit] is above it (for example in tests).
class NotificationsBell extends StatelessWidget {
  const NotificationsBell({
    required this.onPressed,
    this.color = AppColors.onSplash,
    super.key,
  });

  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    Widget bell(int unread) => IconButton(
      onPressed: onPressed,
      tooltip: strings.notificationsTitle,
      color: color,
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 99 ? '99+' : '$unread'),
        backgroundColor: AppColors.error,
        child: Icon(
          unread > 0
              ? Icons.notifications_active_rounded
              : Icons.notifications_none_rounded,
        ),
      ),
    );

    final hasCubit = context.select<NotificationsCubit?, bool>(
      (cubit) => cubit != null,
    );
    if (!hasCubit) return bell(0);
    return BlocSelector<NotificationsCubit, NotificationsState, int>(
      selector: (state) => state.unreadCount,
      builder: (_, unread) => bell(unread),
    );
  }
}
