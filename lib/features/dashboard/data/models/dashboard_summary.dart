import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/presentation/widgets/case_summary_card.dart';

/// Top need category tally for the dashboard overview.
@immutable
class DashboardNeedSummary {
  const DashboardNeedSummary({
    required this.type,
    required this.count,
    required this.urgentCount,
  });

  final NeedType type;
  final int count;
  final int urgentCount;
}

/// Operational snapshot for the charity dashboard.
///
/// Built from the organization's loaded [HouseholdCase]s so the view stays free
/// of aggregation logic and remains fast to render and test.
@immutable
class DashboardSummary {
  const DashboardSummary({
    required this.totalCases,
    required this.waitingReviewCount,
    required this.approvedActiveCount,
    required this.urgentCasesCount,
    required this.totalBeneficiaries,
    required this.thisMonthCasesCount,
    required this.totalUrgentNeeds,
    required this.estimatedNeedsCost,
    required this.statusCounts,
    required this.topNeeds,
    required this.attentionCases,
    required this.recentCases,
  });

  static const Set<CaseStatus> _waitingStatuses = {
    CaseStatus.newCase,
    CaseStatus.underReview,
    CaseStatus.needsCompletion,
  };

  static const Set<CaseStatus> _approvedStatuses = {
    CaseStatus.accepted,
    CaseStatus.approved,
    CaseStatus.completed,
  };

  factory DashboardSummary.build(
    List<HouseholdCase> cases, {
    DateTime? now,
    int attentionLimit = 3,
    int recentLimit = 4,
    int topNeedsLimit = 4,
  }) {
    final clockNow = now ?? DateTime.now();
    final monthStart = DateTime(clockNow.year, clockNow.month);

    var waitingReviewCount = 0;
    var approvedActiveCount = 0;
    var urgentCasesCount = 0;
    var totalBeneficiaries = 0;
    var thisMonthCasesCount = 0;
    var totalUrgentNeeds = 0;
    var estimatedNeedsCost = 0.0;

    final statusCounts = <CaseStatus, int>{};
    final needMap = <NeedType, ({int count, int urgent})>{};

    for (final item in cases) {
      statusCounts[item.status] = (statusCounts[item.status] ?? 0) + 1;
      if (_waitingStatuses.contains(item.status)) waitingReviewCount++;
      if (_approvedStatuses.contains(item.status)) approvedActiveCount++;

      totalBeneficiaries += item.family.size;

      final created = item.createdAt;
      if (created != null && !created.isBefore(monthStart)) {
        thisMonthCasesCount++;
      }

      var hasUrgent = false;
      for (final need in item.needs) {
        final isUrgent = need.priority == NeedPriority.urgent;
        if (isUrgent) {
          hasUrgent = true;
          totalUrgentNeeds++;
        }
        estimatedNeedsCost += need.estimatedCost ?? 0;
        final prev = needMap[need.type];
        needMap[need.type] = (
          count: (prev?.count ?? 0) + 1,
          urgent: (prev?.urgent ?? 0) + (isUrgent ? 1 : 0),
        );
      }
      if (hasUrgent) urgentCasesCount++;
    }

    final sortedNeeds =
        [
          for (final entry in needMap.entries)
            DashboardNeedSummary(
              type: entry.key,
              count: entry.value.count,
              urgentCount: entry.value.urgent,
            ),
        ]..sort((a, b) {
          final byUrgent = b.urgentCount.compareTo(a.urgentCount);
          return byUrgent != 0 ? byUrgent : b.count.compareTo(a.count);
        });

    // Cases that need immediate action: urgent needs first, then cases
    // waiting for completion/review/new, ordered newest-first as tiebreaker.
    final attentionCandidates =
        cases
            .where(
              (c) =>
                  urgentNeedsOf(c) > 0 || _waitingStatuses.contains(c.status),
            )
            .toList()
          ..sort((a, b) {
            final urgentCompare = urgentNeedsOf(b).compareTo(urgentNeedsOf(a));
            if (urgentCompare != 0) return urgentCompare;
            final rankCompare = _attentionRank(
              a.status,
            ).compareTo(_attentionRank(b.status));
            if (rankCompare != 0) return rankCompare;
            return _compareNewestFirst(a.createdAt, b.createdAt);
          });

    final sortedRecent = [...cases]
      ..sort((a, b) => _compareNewestFirst(a.createdAt, b.createdAt));

    return DashboardSummary(
      totalCases: cases.length,
      waitingReviewCount: waitingReviewCount,
      approvedActiveCount: approvedActiveCount,
      urgentCasesCount: urgentCasesCount,
      totalBeneficiaries: totalBeneficiaries,
      thisMonthCasesCount: thisMonthCasesCount,
      totalUrgentNeeds: totalUrgentNeeds,
      estimatedNeedsCost: estimatedNeedsCost,
      statusCounts: Map.unmodifiable({
        for (final status in CaseStatus.values)
          if (statusCounts.containsKey(status)) status: statusCounts[status]!,
      }),
      topNeeds: List.unmodifiable(sortedNeeds.take(topNeedsLimit)),
      attentionCases: List.unmodifiable(
        attentionCandidates.take(attentionLimit),
      ),
      recentCases: List.unmodifiable(sortedRecent.take(recentLimit)),
    );
  }

  static int _attentionRank(CaseStatus status) => switch (status) {
    CaseStatus.needsCompletion => 0,
    CaseStatus.newCase => 1,
    CaseStatus.underReview => 2,
    _ => 3,
  };

  static int _compareNewestFirst(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return b.compareTo(a);
  }

  final int totalCases;
  final int waitingReviewCount;
  final int approvedActiveCount;
  final int urgentCasesCount;
  final int totalBeneficiaries;
  final int thisMonthCasesCount;
  final int totalUrgentNeeds;
  final double estimatedNeedsCost;
  final Map<CaseStatus, int> statusCounts;
  final List<DashboardNeedSummary> topNeeds;
  final List<HouseholdCase> attentionCases;
  final List<HouseholdCase> recentCases;

  bool get isEmpty => totalCases == 0;
}
