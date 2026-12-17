import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/notifications_strings.dart';
import 'package:wasl/core/notifications/data/models/app_notification.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';

/// One notification card; unread ones are highlighted.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    required this.notification,
    required this.onTap,
    super.key,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  (IconData, Color) get _visual => switch (notification.kind) {
    AppNotificationKind.newDonation => (
      Icons.volunteer_activism_rounded,
      AppColors.primary,
    ),
    AppNotificationKind.donationConfirmed => (
      Icons.verified_rounded,
      AppColors.primary,
    ),
    AppNotificationKind.donationRejected => (
      Icons.cancel_outlined,
      AppColors.error,
    ),
    AppNotificationKind.caseCompleted => (
      Icons.task_alt_rounded,
      AppColors.primary,
    ),
    AppNotificationKind.charityApproved => (
      Icons.workspace_premium_rounded,
      AppColors.accent,
    ),
    AppNotificationKind.charityRejected => (
      Icons.report_gmailerrorred_rounded,
      AppColors.warning,
    ),
    AppNotificationKind.inKindNew => (
      Icons.checkroom_rounded,
      AppColors.accent,
    ),
    AppNotificationKind.inKindClaimed => (
      Icons.bookmark_added_rounded,
      AppColors.warning,
    ),
    AppNotificationKind.inKindReceived => (
      Icons.task_alt_rounded,
      AppColors.primary,
    ),
    AppNotificationKind.editRequestReceived => (
      Icons.rate_review_outlined,
      AppColors.accent,
    ),
    AppNotificationKind.editRequestApproved => (
      Icons.check_circle_outline_rounded,
      AppColors.primary,
    ),
    AppNotificationKind.editRequestRejected => (
      Icons.cancel_outlined,
      AppColors.error,
    ),
    AppNotificationKind.editRequestClarification => (
      Icons.help_outline_rounded,
      AppColors.warning,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final (icon, color) = _visual;
    final unread = !notification.read;

    return Material(
      color: unread
          ? AppColors.primary.withValues(alpha: 0.06)
          : AppColors.surface,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: unread
                  ? AppColors.primary.withValues(alpha: 0.3)
                  : AppColors.border,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 21.r),
              ),
              SizedBox(width: 12.r),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            strings.notificationTitle(notification),
                            style: TextStyle(
                              color: AppColors.text,
                              fontSize: 13.5.sp,
                              fontWeight: unread
                                  ? FontWeight.w800
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                        if (unread)
                          Container(
                            width: 8.r,
                            height: 8.r,
                            decoration: const BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 4.r),
                    Text(
                      strings.notificationBody(notification),
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 12.5.sp,
                        height: 1.45,
                      ),
                    ),
                    SizedBox(height: 6.r),
                    Text(
                      formatDisplayDate(notification.createdAt.toLocal()),
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        color: AppColors.muted.withValues(alpha: 0.8),
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
