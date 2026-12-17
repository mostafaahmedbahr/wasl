import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/features/edit_requests/presentation/views/edit_requests_view.dart';
import 'package:wasl/features/in_kind/presentation/views/in_kind_board_view.dart';
import 'package:wasl/features/in_kind/presentation/views/my_in_kind_offers_view.dart';
import 'package:wasl/features/edit_requests/presentation/view_model/states/edit_requests_state.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/notifications_strings.dart';
import 'package:wasl/core/notifications/data/models/app_notification.dart';
import 'package:wasl/core/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:wasl/core/notifications/presentation/states/notifications_state.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/notifications/presentation/widgets/notification_tile.dart';

/// The notification center. Opening it marks everything as read.
class NotificationsView extends StatefulWidget {
  const NotificationsView({this.onOpenDonations, super.key});

  /// Opens the donations tab when a donation notification is tapped.
  final VoidCallback? onOpenDonations;

  /// Pushes the center, sharing the shell's [NotificationsCubit].
  static Route<void> route(
    BuildContext context, {
    VoidCallback? onOpenDonations,
  }) {
    final cubit = context.read<NotificationsCubit>();
    return MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: NotificationsView(onOpenDonations: onOpenDonations),
      ),
    );
  }

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  // Captured in initState: a lazy `late final` would first be read in
  // dispose(), when looking up the provider is no longer allowed.
  late final NotificationsCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<NotificationsCubit>();
  }

  @override
  void dispose() {
    // Read once seen; keeps the "new" highlight while the page is open.
    _cubit.markAllRead();
    super.dispose();
  }

  void _open(AppNotification notification) {
    if (notification.kind.isInKind) {
      Navigator.of(context).push(
        notification.kind == AppNotificationKind.inKindNew
            ? InKindBoardView.route()
            : MyInKindOffersView.route(),
      );
      return;
    }
    if (notification.kind.isEditRequest) {
      Navigator.of(
        context,
      ).push(EditRequestsView.route(mode: EditRequestsMode.charity));
      return;
    }
    final openDonations = widget.onOpenDonations;
    final isDonation =
        notification.kind != AppNotificationKind.charityApproved &&
        notification.kind != AppNotificationKind.charityRejected;
    if (!isDonation || openDonations == null) return;
    Navigator.of(context).pop();
    openDonations();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(strings.notificationsTitle),
        actions: [
          BlocSelector<NotificationsCubit, NotificationsState, bool>(
            selector: (state) => state.items.isNotEmpty,
            builder: (context, hasItems) => hasItems
                ? IconButton(
                    tooltip: strings.notificationsClear,
                    onPressed: _cubit.clear,
                    icon: const Icon(Icons.delete_sweep_outlined),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          if (state.items.isEmpty) {
            return _Empty(message: strings.notificationsEmpty);
          }
          return ListView.separated(
            padding: EdgeInsets.fromLTRB(14.r, 14.r, 14.r, 28.r),
            itemCount: state.items.length + 1,
            separatorBuilder: (_, _) => SizedBox(height: 10.r),
            itemBuilder: (context, index) {
              if (index == state.items.length) {
                return Text(
                  strings.notificationsDeliveryNote,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted, fontSize: 11.5.sp),
                );
              }
              final item = state.items[index];
              return NotificationTile(
                key: ValueKey(item.key),
                notification: item,
                onTap: () => _open(item),
              );
            },
          );
        },
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 48.r,
              color: AppColors.muted,
            ),
            SizedBox(height: 12.r),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 13.sp,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
