import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/dashboard_strings.dart';
import 'package:wasl/core/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// "N donations waiting for your review", shown only when there are some.
/// The count comes live from the notification center.
class DashboardPendingDonationsBanner extends StatelessWidget {
  const DashboardPendingDonationsBanner({required this.onOpen, super.key});

  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final pending = context.select<NotificationsCubit?, int>(
      (cubit) => cubit?.state.pendingDonations ?? 0,
    );
    if (pending == 0) return const SizedBox.shrink();
    final strings = context.strings;

    return Padding(
      padding: EdgeInsets.only(bottom: 14.r),
      child: Material(
        color: AppColors.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18.r),
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(18.r),
          child: Padding(
            padding: EdgeInsets.all(14.r),
            child: Row(
              children: [
                Container(
                  width: 42.r,
                  height: 42.r,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.onAccent,
                    size: 22.r,
                  ),
                ),
                SizedBox(width: 12.r),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.dashboardPendingDonations(pending),
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2.r),
                      Text(
                        strings.dashboardPendingDonationsHint,
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12.sp,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onOpen != null) ...[
                  SizedBox(width: 8.r),
                  Text(
                    strings.dashboardReviewNow,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
