import 'package:flutter/foundation.dart';

import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/reports_strings.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/features/reports/data/models/case_report.dart';

/// One sheet, row by row as it should appear.
@immutable
class ReportSheet {
  const ReportSheet({required this.name, required this.rows});

  final String name;

  /// Cells are `String`, `int`, `double` or `null`.
  final List<List<Object?>> rows;
}

/// A localized, export-ready copy of a report. Holds aggregated figures and
/// anonymous case rows only: no names, national IDs, phones or addresses.
@immutable
class ReportWorkbook {
  const ReportWorkbook({
    required this.fileName,
    required this.title,
    required this.sheets,
    required this.rightToLeft,
  });

  final String fileName;
  final String title;
  final List<ReportSheet> sheets;
  final bool rightToLeft;

  factory ReportWorkbook.build({
    required CaseReport report,
    required List<HouseholdCase> cases,
    required AppStrings strings,
    required DateTime now,
  }) {
    final ar = strings.isArabic;
    final periodLabel = strings.reportsPeriod(report.period);
    final start = report.period.startFrom(now);
    final inPeriod = [
      for (final item in cases)
        if (start == null ||
            (item.createdAt != null && !item.createdAt!.isBefore(start)))
          item,
    ];
    double round(double value) => (value * 100).roundToDouble() / 100;
    String percent(double share) => '${(share * 100).toStringAsFixed(1)}%';

    final summary = <List<Object?>>[
      [strings.reportsExportTitle(periodLabel), null],
      [strings.reportsExportGenerated(formatDisplayDate(now)), null],
      [strings.reportsExportPrivacy, null],
      [null, null],
      [strings.reportsColItem, strings.reportsColValue],
      [strings.reportsCases, report.totalCases],
      [strings.reportsIndividuals, report.individuals],
      [strings.reportsUrgentCases, report.urgentCases],
      [strings.reportsAverageFamily, round(report.averageFamilySize)],
      [strings.reportsChildren, report.children],
      [strings.reportsElderly, report.elderly],
      [strings.reportsDisabled, report.disabled],
      [strings.reportsStudents, report.students],
      [strings.reportsAverageIncome, round(report.averageIncome)],
      [strings.reportsAverageExpenses, round(report.averageExpenses)],
      [strings.reportsAverageGap, round(report.averageGap)],
      [strings.reportsDebtShare, percent(report.debtShare)],
      [strings.reportsNoBreadwinnerShare, percent(report.noBreadwinnerShare)],
      [strings.reportsHealthShare, percent(report.healthIssuesShare)],
      [strings.reportsEstimatedCost, round(report.estimatedNeedsCost)],
      [null, null],
      [strings.reportsByStatus, strings.reportsColCount],
      for (final entry in report.statusCounts.entries)
        if (entry.value > 0) [entry.key.label(ar), entry.value],
      [null, null],
      [strings.reportsByClassification, strings.reportsColCount],
      for (final entry in report.classificationCounts.entries)
        [entry.key.label(ar), entry.value],
      [null, null],
      [strings.reportsByGovernorate, strings.reportsColCount],
      for (final entry in report.governorateCounts.entries)
        [
          entry.key.isEmpty
              ? strings.reportsUnknown
              : RegistrationCatalog.governorateLabel(entry.key, ar),
          entry.value,
        ],
    ];

    final needs = <List<Object?>>[
      [strings.reportsNeeds, strings.reportsColCount, strings.reportsColUrgent],
      for (final entry in report.needCounts.entries)
        [entry.key.label(ar), entry.value.count, entry.value.urgent],
    ];

    final caseRows = <List<Object?>>[
      [
        strings.reportsColCaseCode,
        strings.reportsColStatus,
        strings.reportsColGovernorate,
        strings.reportsColArea,
        strings.reportsColFamily,
        strings.reportsColClassification,
        strings.reportsColNeeds,
        strings.reportsColUrgentNeeds,
        strings.reportsColCost,
        strings.reportsColCreated,
      ],
      for (final item in inPeriod)
        [
          item.caseCode,
          item.status.label(ar),
          RegistrationCatalog.governorateLabel(item.address.governorate, ar),
          RegistrationCatalog.areaLabel(
            item.address.governorate,
            item.address.area,
            ar,
          ),
          item.family.size,
          item.assessment.classification.label(ar),
          item.needs.map((need) => need.type.label(ar)).join('، '),
          item.needs
              .where((need) => need.priority == NeedPriority.urgent)
              .length,
          round(
            item.needs.fold<double>(
              0,
              (sum, need) => sum + (need.estimatedCost ?? 0),
            ),
          ),
          formatDisplayDate(item.createdAt),
        ],
    ];

    return ReportWorkbook(
      fileName: 'wasl-report-${report.period.name}-${formatDateOnly(now)}.xlsx',
      title: strings.reportsExportTitle(periodLabel),
      rightToLeft: ar,
      sheets: [
        ReportSheet(name: strings.reportsSheetSummary, rows: summary),
        ReportSheet(name: strings.reportsSheetCases, rows: caseRows),
        ReportSheet(name: strings.reportsSheetNeeds, rows: needs),
      ],
    );
  }
}
