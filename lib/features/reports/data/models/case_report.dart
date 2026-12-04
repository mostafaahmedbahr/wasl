import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/features/reports/data/models/report_period.dart';

/// Count of one need type and how many of those are urgent.
@immutable
class NeedTally {
  const NeedTally({required this.count, required this.urgent});

  final int count;
  final int urgent;
}

/// Aggregated figures over a charity's cases for one [ReportPeriod].
///
/// Only totals, shares and averages: no name, phone or ID ever reaches a
/// report (docs/06-phasing.md, "no report reveals identity").
@immutable
class CaseReport {
  const CaseReport({
    required this.period,
    required this.totalCases,
    required this.allTimeCases,
    required this.statusCounts,
    required this.classificationCounts,
    required this.governorateCounts,
    required this.needCounts,
    required this.urgentCases,
    required this.estimatedNeedsCost,
    required this.individuals,
    required this.children,
    required this.elderly,
    required this.disabled,
    required this.students,
    required this.averageIncome,
    required this.averageExpenses,
    required this.debtShare,
    required this.noBreadwinnerShare,
    required this.healthIssuesShare,
    required this.monthlyTrend,
  });

  /// Builds the report for [period] from every loaded case. [monthlyTrend]
  /// always covers the last six months, whatever the period.
  factory CaseReport.build(
    List<HouseholdCase> cases, {
    required ReportPeriod period,
    required DateTime now,
  }) {
    final start = period.startFrom(now);
    final inPeriod = start == null
        ? cases
        : cases
              .where(
                (c) => c.createdAt != null && !c.createdAt!.isBefore(start),
              )
              .toList(growable: false);

    Map<K, int> countBy<K>(K Function(HouseholdCase) key) {
      final counts = <K, int>{};
      for (final item in inPeriod) {
        final k = key(item);
        counts[k] = (counts[k] ?? 0) + 1;
      }
      return counts;
    }

    Map<K, int> sorted<K>(Map<K, int> counts) => Map.fromEntries(
      counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );

    final needCounts = <NeedType, NeedTally>{};
    var cost = 0.0;
    var urgentCases = 0;
    for (final item in inPeriod) {
      var hasUrgent = false;
      for (final need in item.needs) {
        final isUrgent = need.priority == NeedPriority.urgent;
        hasUrgent = hasUrgent || isUrgent;
        final tally = needCounts[need.type];
        needCounts[need.type] = NeedTally(
          count: (tally?.count ?? 0) + 1,
          urgent: (tally?.urgent ?? 0) + (isUrgent ? 1 : 0),
        );
        cost += need.estimatedCost ?? 0;
      }
      if (hasUrgent) urgentCases++;
    }

    int sum(int Function(HouseholdCase) value) =>
        inPeriod.fold(0, (total, item) => total + value(item));
    double average(double Function(HouseholdCase) value) => inPeriod.isEmpty
        ? 0
        : inPeriod.fold(0.0, (total, item) => total + value(item)) /
              inPeriod.length;
    double share(bool Function(HouseholdCase) test) =>
        inPeriod.isEmpty ? 0 : inPeriod.where(test).length / inPeriod.length;

    final trend = <(DateTime, int)>[
      for (var back = 5; back >= 0; back--)
        (DateTime(now.year, now.month - back), 0),
    ];
    for (final item in cases) {
      final created = item.createdAt;
      if (created == null) continue;
      final index = trend.indexWhere(
        (entry) =>
            entry.$1.year == created.year && entry.$1.month == created.month,
      );
      if (index >= 0) trend[index] = (trend[index].$1, trend[index].$2 + 1);
    }

    final statuses = countBy((c) => c.status);
    return CaseReport(
      period: period,
      totalCases: inPeriod.length,
      allTimeCases: cases.length,
      statusCounts: {
        for (final status in CaseStatus.values)
          if (statuses.containsKey(status)) status: statuses[status]!,
      },
      classificationCounts: sorted(countBy((c) => c.assessment.classification)),
      governorateCounts: sorted(countBy((c) => c.address.governorate)),
      needCounts: Map.fromEntries(
        needCounts.entries.toList()
          ..sort((a, b) => b.value.count.compareTo(a.value.count)),
      ),
      urgentCases: urgentCases,
      estimatedNeedsCost: cost,
      individuals: sum((c) => c.family.size),
      children: sum((c) => c.family.childrenCount),
      elderly: sum((c) => c.family.elderlyCount),
      disabled: sum((c) => c.family.disabledCount),
      students: sum((c) => c.family.studentsCount),
      averageIncome: average((c) => c.assessment.monthlyIncome),
      averageExpenses: average((c) => c.assessment.monthlyExpenses),
      debtShare: share((c) => c.assessment.hasDebts),
      noBreadwinnerShare: share((c) => !c.assessment.hasBreadwinner),
      healthIssuesShare: share((c) => c.assessment.hasHealthIssues),
      monthlyTrend: List.unmodifiable(trend),
    );
  }

  final ReportPeriod period;

  /// Cases registered inside the period.
  final int totalCases;
  final int allTimeCases;

  /// In lifecycle order; only statuses that occur.
  final Map<CaseStatus, int> statusCounts;

  /// Largest first.
  final Map<CaseClassification, int> classificationCounts;

  /// Governorate id → cases, largest first.
  final Map<String, int> governorateCounts;

  /// Most requested first.
  final Map<NeedType, NeedTally> needCounts;
  final int urgentCases;
  final double estimatedNeedsCost;

  final int individuals;
  final int children;
  final int elderly;
  final int disabled;
  final int students;

  final double averageIncome;
  final double averageExpenses;
  double get averageGap => averageIncome - averageExpenses;

  /// 0–1 shares of the period's cases.
  final double debtShare;
  final double noBreadwinnerShare;
  final double healthIssuesShare;

  /// Six (first day of month, cases registered) pairs, oldest first.
  final List<(DateTime, int)> monthlyTrend;

  bool get isEmpty => totalCases == 0;

  double get averageFamilySize =>
      totalCases == 0 ? 0 : individuals / totalCases;
}
