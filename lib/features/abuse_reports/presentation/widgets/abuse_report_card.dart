import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/abuse_reports_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/widgets/app_card.dart';
import 'package:wasl/features/abuse_reports/data/models/abuse_report.dart';

/// One report in the admin list: who, about what, why, and — while it is
/// open — the actions (REP-5).
class AbuseReportCard extends StatelessWidget {
  const AbuseReportCard({
    required this.report,
    required this.busy,
    required this.charitySuspended,
    required this.onOpenCase,
    required this.onSuspendCharity,
    required this.onDecide,
    super.key,
  });

  final AbuseReport report;
  final bool busy;

  /// The reported charity was suspended from this screen.
  final bool charitySuspended;
  final VoidCallback onOpenCase;
  final VoidCallback onSuspendCharity;
  final ValueChanged<AbuseReportStatus> onDecide;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final statusColor = switch (report.status) {
      AbuseReportStatus.open => AppColors.warning,
      AbuseReportStatus.resolved => AppColors.primary,
      AbuseReportStatus.dismissed => AppColors.muted,
    };
    final targetIcon = report.target == AbuseReportTarget.charity
        ? Icons.apartment_rounded
        : Icons.folder_shared_rounded;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 19.r,
                backgroundColor: AppColors.error.withValues(alpha: 0.1),
                child: Icon(targetIcon, color: AppColors.error, size: 19.r),
              ),
              SizedBox(width: 10.r),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.reportReasonLabel(report.reason),
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2.r),
                    Text(
                      '${strings.reportTargetLabel(report.target)} · '
                      '${formatDisplayDate(report.createdAt)}',
                      style: appMetaTextStyle(),
                    ),
                  ],
                ),
              ),
              AppBadge(
                label: strings.reportStatusLabel(report.status),
                color: statusColor,
              ),
            ],
          ),
          SizedBox(height: 10.r),
          Text(strings.reportCase(report.caseTitle), style: _body),
          Text(strings.reportCharity(report.orgName), style: _body),
          Text(
            strings.reportBy(report.reporterName),
            style: appMetaTextStyle(),
          ),
          if (report.details.isNotEmpty) ...[
            SizedBox(height: 8.r),
            Container(
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(report.details, style: _body),
            ),
          ],
          if (report.resolutionNote != null) ...[
            SizedBox(height: 8.r),
            Text(
              strings.reportDecisionNote(report.resolutionNote!),
              style: appMetaTextStyle(),
            ),
          ],
          SizedBox(height: 12.r),
          if (busy)
            const Center(
              child: SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            )
          else ...[
            Wrap(
              spacing: 8.r,
              runSpacing: 6.r,
              children: [
                TextButton.icon(
                  onPressed: onOpenCase,
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: Text(strings.reportOpenCase),
                ),
                if (!charitySuspended)
                  TextButton.icon(
                    key: ValueKey('report-suspend-${report.id}'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                    onPressed: onSuspendCharity,
                    icon: const Icon(Icons.block_rounded),
                    label: Text(strings.reportSuspendCharity),
                  ),
              ],
            ),
            if (report.status.isOpen) ...[
              SizedBox(height: 6.r),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      key: ValueKey('report-resolve-${report.id}'),
                      onPressed: () => onDecide(AbuseReportStatus.resolved),
                      icon: const Icon(Icons.task_alt_rounded),
                      label: Text(strings.reportResolve),
                    ),
                  ),
                  SizedBox(width: 10.r),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: ValueKey('report-dismiss-${report.id}'),
                      onPressed: () => onDecide(AbuseReportStatus.dismissed),
                      icon: const Icon(Icons.close_rounded),
                      label: Text(strings.reportDismiss),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  TextStyle get _body =>
      TextStyle(color: AppColors.text, fontSize: 12.5.sp, height: 1.5);
}
