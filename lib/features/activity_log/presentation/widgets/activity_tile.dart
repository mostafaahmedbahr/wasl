import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/activity_log_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/widgets/app_card.dart';
import 'package:wasl/features/activity_log/data/models/activity_entry.dart';

/// One activity: an icon for its kind, the sentence, the reason (if any)
/// and the date.
class ActivityTile extends StatelessWidget {
  const ActivityTile({required this.entry, super.key});

  final ActivityEntry entry;

  (IconData, Color) get _visual => switch (entry.kind) {
    ActivityKind.caseCreated => (Icons.note_add_outlined, AppColors.primary),
    ActivityKind.statusChanged => (Icons.swap_horiz_rounded, AppColors.accent),
    ActivityKind.casePublished => (Icons.campaign_rounded, AppColors.accent),
    ActivityKind.donationConfirmed => (
      Icons.verified_rounded,
      AppColors.primary,
    ),
    ActivityKind.donationRejected => (Icons.cancel_outlined, AppColors.error),
    ActivityKind.aidRecorded => (
      Icons.volunteer_activism_rounded,
      AppColors.primary,
    ),
    ActivityKind.staffAdded => (
      Icons.person_add_alt_1_rounded,
      AppColors.primary,
    ),
    ActivityKind.staffUpdated => (
      Icons.manage_accounts_rounded,
      AppColors.warning,
    ),
    ActivityKind.editRequestDecided => (
      Icons.rate_review_outlined,
      AppColors.accent,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final (icon, color) = _visual;
    final reason = entry.reason;
    final time =
        '${entry.at.hour.toString().padLeft(2, '0')}:'
        '${entry.at.minute.toString().padLeft(2, '0')}';

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18.r,
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(icon, color: color, size: 20.r),
          ),
          SizedBox(width: 12.r),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.activityLine(entry),
                  style: TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5.sp,
                    height: 1.4,
                  ),
                ),
                if (reason != null && reason.isNotEmpty) ...[
                  SizedBox(height: 4.r),
                  Text(
                    '«$reason»',
                    style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
                  ),
                ],
                SizedBox(height: 4.r),
                Text(
                  '${formatDisplayDate(entry.at)} · $time',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: AppColors.muted, fontSize: 11.5.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
