import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/presentation/widgets/case_status_badge.dart';
import 'package:wasl/core/cases/presentation/widgets/case_summary_card.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/add_case_strings.dart';
import 'package:wasl/core/lang/dashboard_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/info_section.dart';
import 'package:wasl/features/dashboard/data/models/dashboard_summary.dart';

/// Compact operational pulse row: beneficiaries covered, cases added this
/// month, and total estimated cost of requested needs.
class DashboardImpactStrip extends StatelessWidget {
  const DashboardImpactStrip({required this.summary, super.key});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final items = [
      (
        Icons.groups_2_rounded,
        '${summary.totalBeneficiaries}',
        strings.dashboardBeneficiariesLabel,
      ),
      (
        Icons.calendar_month_rounded,
        '${summary.thisMonthCasesCount}',
        strings.dashboardThisMonthLabel,
      ),
      (
        Icons.payments_outlined,
        '${summary.estimatedNeedsCost.toStringAsFixed(0)} ${strings.addCaseCurrency}',
        strings.dashboardEstimatedNeedsLabel,
      ),
    ];

    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(width: 8.r),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 10.r),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(items[i].$1, size: 17.r, color: AppColors.primary),
                  SizedBox(height: 6.r),
                  Text(
                    items[i].$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2.r),
                  Text(
                    items[i].$3,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColors.muted, fontSize: 10.sp),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Case workflow pipeline breakdown across statuses.
class DashboardPipelineSection extends StatelessWidget {
  const DashboardPipelineSection({required this.summary, super.key});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;

    return InfoSection(
      title: strings.dashboardPipelineTitle,
      icon: Icons.fact_check_outlined,
      children: [
        for (final entry in summary.statusCounts.entries)
          _DistributionRow(
            label: entry.key.label(isArabic),
            count: entry.value,
            total: summary.totalCases,
            color: caseStatusColor(entry.key),
            trailingText: '${entry.value}',
          ),
      ],
    );
  }
}

/// Top requested need categories across the charity's cases.
class DashboardTopNeedsSection extends StatelessWidget {
  const DashboardTopNeedsSection({required this.summary, super.key});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    final maxCount = summary.topNeeds.fold<int>(
      0,
      (m, n) => n.count > m ? n.count : m,
    );

    return InfoSection(
      title: strings.dashboardTopNeedsTitle,
      icon: Icons.volunteer_activism_outlined,
      children: [
        for (final need in summary.topNeeds)
          _DistributionRow(
            label: need.type.label(isArabic),
            count: need.count,
            total: maxCount,
            color: need.urgentCount > 0 ? AppColors.warning : AppColors.primary,
            trailingText: strings.dashboardNeedSummary(
              need.count,
              need.urgentCount,
            ),
          ),
      ],
    );
  }
}

class _DistributionRow extends StatelessWidget {
  const _DistributionRow({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
    required this.trailingText,
  });

  final String label;
  final int count;
  final int total;
  final Color color;
  final String trailingText;

  @override
  Widget build(BuildContext context) {
    final fraction = total == 0 ? 0.0 : (count / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(width: 8.r),
            Text(
              trailingText,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: 5.r),
        ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 7.r,
            color: color,
            backgroundColor: AppColors.surfaceMuted,
          ),
        ),
      ],
    );
  }
}

/// Titled list of case cards (used for both urgent/attention queue and recent
/// cases) with an optional "view all" action.
class DashboardCasesSection extends StatelessWidget {
  const DashboardCasesSection({
    required this.title,
    required this.icon,
    required this.cases,
    required this.onOpenCase,
    this.emptyMessage,
    this.onViewAll,
    super.key,
  });

  final String title;
  final IconData icon;
  final List<HouseholdCase> cases;
  final ValueChanged<HouseholdCase> onOpenCase;
  final String? emptyMessage;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: 18.r, color: AppColors.primary),
            SizedBox(width: 6.r),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (onViewAll != null)
              TextButton(
                onPressed: onViewAll,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.symmetric(horizontal: 8.r),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  strings.dashboardViewAll,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: 8.r),
        if (cases.isEmpty && emptyMessage != null)
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 20.r,
                  color: AppColors.primary,
                ),
                SizedBox(width: 8.r),
                Expanded(
                  child: Text(
                    emptyMessage!,
                    style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
                  ),
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < cases.length; i++) ...[
            if (i > 0) SizedBox(height: 10.r),
            CaseSummaryCard(
              householdCase: cases[i],
              onTap: () => onOpenCase(cases[i]),
            ),
          ],
      ],
    );
  }
}
