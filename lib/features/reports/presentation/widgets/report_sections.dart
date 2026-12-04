import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/cases/presentation/widgets/case_status_badge.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/add_case_strings.dart';
import 'package:wasl/core/lang/reports_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/info_section.dart';
import 'package:wasl/features/reports/data/models/case_report.dart';
import 'package:wasl/features/reports/presentation/widgets/report_charts.dart';

const _monthsAr = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', //
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];
const _monthsEn = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// The report body: trend, status, classification, places, needs, families
/// and finances, each in its own card.
class ReportSections extends StatelessWidget {
  const ReportSections({required this.report, super.key});

  final CaseReport report;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    String amount(double value) =>
        '${value.toStringAsFixed(0)} ${strings.addCaseCurrency}';

    final trend = InfoSection(
      title: strings.reportsTrend,
      icon: Icons.bar_chart_rounded,
      children: [
        Text(
          strings.reportsTrendNote,
          style: TextStyle(color: AppColors.muted, fontSize: 11.sp),
        ),
        ReportTrendChart(
          points: report.monthlyTrend,
          monthLabel: (month) =>
              (isArabic ? _monthsAr : _monthsEn)[month.month - 1],
        ),
      ],
    );

    if (report.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _EmptyPeriod(message: strings.reportsEmpty),
          SizedBox(height: 12.r),
          trend,
        ],
      );
    }

    final sections = <Widget>[
      trend,
      InfoSection(
        title: strings.reportsByStatus,
        icon: Icons.fact_check_outlined,
        children: [
          ReportBarList(
            total: report.totalCases,
            bars: [
              for (final MapEntry(key: status, value: count)
                  in report.statusCounts.entries)
                ReportBar(
                  label: status.label(isArabic),
                  value: count,
                  color: caseStatusColor(status),
                ),
            ],
          ),
        ],
      ),
      InfoSection(
        title: strings.reportsByClassification,
        icon: Icons.category_outlined,
        children: [
          ReportBarList(
            total: report.totalCases,
            bars: [
              for (final MapEntry(key: classification, value: count)
                  in report.classificationCounts.entries)
                ReportBar(label: classification.label(isArabic), value: count),
            ],
          ),
        ],
      ),
      InfoSection(
        title: strings.reportsByGovernorate,
        icon: Icons.map_outlined,
        children: [
          ReportBarList(
            total: report.totalCases,
            bars: [
              for (final MapEntry(key: id, value: count)
                  in report.governorateCounts.entries.take(6))
                ReportBar(
                  label: id.isEmpty
                      ? strings.reportsUnknown
                      : RegistrationCatalog.governorateLabel(id, isArabic),
                  value: count,
                ),
            ],
          ),
        ],
      ),
      InfoSection(
        title: strings.reportsNeeds,
        icon: Icons.volunteer_activism_outlined,
        children: [
          if (report.needCounts.isEmpty)
            InfoRow(label: strings.reportsNeeds, value: strings.addCaseNoNeeds)
          else
            ReportBarList(
              total: report.needCounts.values.fold(0, (t, n) => t + n.count),
              bars: [
                for (final MapEntry(key: type, value: tally)
                    in report.needCounts.entries)
                  ReportBar(
                    label: type.label(isArabic),
                    value: tally.count,
                    note: tally.urgent > 0
                        ? strings.reportsUrgentOf(tally.urgent)
                        : null,
                  ),
              ],
            ),
          if (report.estimatedNeedsCost > 0)
            InfoRow(
              label: strings.reportsEstimatedCost,
              value: amount(report.estimatedNeedsCost),
            ),
        ],
      ),
      InfoSection(
        title: strings.reportsFamilies,
        icon: Icons.family_restroom_rounded,
        children: [
          _CountTiles(
            counts: [
              (
                strings.reportsIndividuals,
                report.individuals,
                Icons.groups_2_rounded,
              ),
              (
                strings.reportsChildren,
                report.children,
                Icons.child_care_rounded,
              ),
              (strings.reportsElderly, report.elderly, Icons.elderly_rounded),
              (
                strings.reportsDisabled,
                report.disabled,
                Icons.accessible_rounded,
              ),
              (strings.reportsStudents, report.students, Icons.school_outlined),
            ],
          ),
        ],
      ),
      InfoSection(
        title: strings.reportsFinance,
        icon: Icons.account_balance_wallet_outlined,
        children: [
          InfoRow(
            label: strings.reportsAverageIncome,
            value: amount(report.averageIncome),
          ),
          InfoRow(
            label: strings.reportsAverageExpenses,
            value: amount(report.averageExpenses),
          ),
          InfoRow(
            label: strings.reportsAverageGap,
            value: amount(report.averageGap),
          ),
          ReportShareRow(
            label: strings.reportsDebtShare,
            share: report.debtShare,
            icon: Icons.receipt_long_outlined,
          ),
          ReportShareRow(
            label: strings.reportsNoBreadwinnerShare,
            share: report.noBreadwinnerShare,
            icon: Icons.person_off_outlined,
          ),
          ReportShareRow(
            label: strings.reportsHealthShare,
            share: report.healthIssuesShare,
            icon: Icons.medical_services_outlined,
          ),
        ],
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < sections.length; i++) ...[
          if (i > 0) SizedBox(height: 12.r),
          sections[i],
        ],
      ],
    );
  }
}

class _CountTiles extends StatelessWidget {
  const _CountTiles({required this.counts});

  final List<(String, int, IconData)> counts;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = 8.r;
        final width = (constraints.maxWidth - gap * 2) / 3;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (label, value, icon) in counts)
              Container(
                width: width,
                padding: EdgeInsets.symmetric(vertical: 10.r, horizontal: 6.r),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Column(
                  children: [
                    Icon(icon, size: 16.r, color: AppColors.primary),
                    SizedBox(height: 4.r),
                    Text(
                      '$value',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: AppColors.muted, fontSize: 10.sp),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _EmptyPeriod extends StatelessWidget {
  const _EmptyPeriod({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(Icons.event_busy_rounded, size: 36.r, color: AppColors.muted),
          SizedBox(height: 8.r),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 12.5.sp),
          ),
        ],
      ),
    );
  }
}
