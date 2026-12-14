import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/dashboard_strings.dart';
import 'package:wasl/core/lang/edit_requests_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// "N edit requests await your decision", shown only when there are some.
class DashboardEditRequestsBanner extends StatelessWidget {
  const DashboardEditRequestsBanner({
    required this.count,
    required this.onOpen,
    super.key,
  });

  final int count;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    final strings = context.strings;
    final radius = BorderRadius.circular(18.r);

    return Padding(
      padding: EdgeInsets.only(bottom: 14.r),
      child: Material(
        key: const ValueKey('dashboard-edit-requests'),
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: radius,
        child: InkWell(
          onTap: onOpen,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.all(14.r),
            child: Row(
              children: [
                Container(
                  width: 42.r,
                  height: 42.r,
                  decoration: const BoxDecoration(
                    color: AppColors.warning,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.rate_review_rounded,
                    color: Colors.white,
                    size: 22.r,
                  ),
                ),
                SizedBox(width: 12.r),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.dashboardEditRequests(count),
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2.r),
                      Text(
                        strings.dashboardEditRequestsHint,
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12.sp,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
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
            ),
          ),
        ),
      ),
    );
  }
}
