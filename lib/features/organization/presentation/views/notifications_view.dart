import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/widgets/empty_state.dart';
import '../../../shared/presentation/widgets/filter_chips.dart';
import '../../../shared/presentation/widgets/notification_tile.dart';
import '../widgets/org_page_header.dart';
import '../cubit/notifications_cubit.dart';

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final state = context.watch<NotificationsCubit>().state;
    final cubit = context.read<NotificationsCubit>();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 18, 18, 10),
            child: OrgPageHeader(
              title: ui.navNotifications,
              subtitle: ui.notificationsSubtitle,
              count: state.unreadCount,
              actionLabel: state.unreadCount > 0 ? ui.notificationsMarkAll : null,
              onAction: cubit.markAllRead,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: FilterChips(
              values: const ['all', 'unread'],
              selected: state.filter,
              onSelected: cubit.filterChanged,
              labelFor: (value) => value == 'all' ? ui.all : ui.notificationsUnread,
            ),
          ),
        ),
        if (state.visible.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: EmptyState(
                icon: Icons.notifications_none_outlined,
                message: ui.notificationsEmpty,
              ),
            ),
          )
        else
          SliverList.builder(
            itemCount: state.visible.length,
            itemBuilder: (context, index) {
              final item = state.visible[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: NotificationTile(
                      item: item,
                      onTap: () => cubit.markRead(item.id),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
