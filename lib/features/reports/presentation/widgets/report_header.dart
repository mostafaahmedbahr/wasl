import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/reports_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/reports/data/models/case_report.dart';
import 'package:wasl/features/reports/data/models/report_period.dart';

/// Dark green top of the reports screen: title, refresh, the period picker
/// and four headline figures for the selected period.
class ReportHeader extends StatelessWidget {
  const ReportHeader({
    required this.period,
    required this.onPeriodChanged,
    required this.onRefresh,
    this.onExport,
    this.isExporting = false,
    this.report,
    super.key,
  });

  final ReportPeriod period;
  final ValueChanged<ReportPeriod> onPeriodChanged;
  final VoidCallback? onRefresh;

  /// `null` hides the export button (nothing to export yet).
  final VoidCallback? onExport;
  final bool isExporting;
  final CaseReport? report;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final report = this.report;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            AppColors.splashTop,
            AppColors.splashMiddle,
            AppColors.primary,
          ],
          stops: [0, 0.45, 1],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32.r)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18.r, 12.r, 10.r, 18.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 42.r,
                    height: 42.r,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(13.r),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Icon(
                      Icons.insights_rounded,
                      color: AppColors.accent,
                      size: 22.r,
                    ),
                  ),
                  SizedBox(width: 10.r),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.reportsTitle,
                          style: TextStyle(
                            color: AppColors.onSplash,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          strings.reportsSubtitle(report?.allTimeCases ?? 0),
                          style: TextStyle(
                            color: AppColors.onSplashMuted,
                            fontSize: 11.sp,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onRefresh,
                    tooltip: strings.refresh,
                    color: AppColors.onSplash,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              SizedBox(height: 14.r),
              _PeriodPicker(selected: period, onChanged: onPeriodChanged),
              if (report != null) ...[
                SizedBox(height: 14.r),
                _Headlines(report: report, strings: strings),
              ],
              if (onExport != null) ...[
                SizedBox(height: 12.r),
                OutlinedButton.icon(
                  onPressed: isExporting ? null : onExport,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.onSplash,
                    disabledForegroundColor: AppColors.onSplashMuted,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                    minimumSize: Size.fromHeight(44.r),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  icon: isExporting
                      ? SizedBox(
                          width: 16.r,
                          height: 16.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onSplash,
                          ),
                        )
                      : Icon(Icons.table_view_rounded, size: 18.r),
                  label: Text(strings.reportsExport),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Segmented control on glass.
class _PeriodPicker extends StatelessWidget {
  const _PeriodPicker({required this.selected, required this.onChanged});

  final ReportPeriod selected;
  final ValueChanged<ReportPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Container(
      padding: EdgeInsets.all(4.r),
      margin: EdgeInsetsDirectional.only(end: 8.r),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          for (final period in ReportPeriod.values)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(period),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(vertical: 8.r),
                  decoration: BoxDecoration(
                    color: period == selected
                        ? AppColors.accent
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    strings.reportsPeriod(period),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: period == selected
                          ? AppColors.onAccent
                          : AppColors.onSplashMuted,
                      fontSize: 11.sp,
                      fontWeight: period == selected
                          ? FontWeight.w800
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Headlines extends StatelessWidget {
  const _Headlines({required this.report, required this.strings});

  final CaseReport report;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final average = report.averageFamilySize;
    final tiles = [
      (Icons.folder_copy_rounded, '${report.totalCases}', strings.reportsCases),
      (
        Icons.groups_2_rounded,
        '${report.individuals}',
        strings.reportsIndividuals,
      ),
      (
        Icons.priority_high_rounded,
        '${report.urgentCases}',
        strings.reportsUrgentCases,
      ),
      (
        Icons.family_restroom_rounded,
        average == average.roundToDouble()
            ? average.toStringAsFixed(0)
            : average.toStringAsFixed(1),
        strings.reportsAverageFamily,
      ),
    ];

    return Padding(
      padding: EdgeInsetsDirectional.only(end: 8.r),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gap = 8.r;
          final width = (constraints.maxWidth - gap) / 2;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final (icon, value, label) in tiles)
                Container(
                  width: width,
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(icon, color: AppColors.accent, size: 20.r),
                      SizedBox(width: 10.r),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              value,
                              style: TextStyle(
                                color: AppColors.onSplash,
                                fontSize: 19.sp,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                              ),
                            ),
                            Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.onSplashMuted,
                                fontSize: 10.5.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
