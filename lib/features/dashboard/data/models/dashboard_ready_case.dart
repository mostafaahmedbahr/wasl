import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/public_case_item.dart';

/// A case whose donations reached the required amount while the family has
/// not received the aid yet: the charity's next job is to deliver it and
/// mark it "Aid delivered".
@immutable
class DashboardReadyCase {
  const DashboardReadyCase({required this.householdCase, required this.item});

  final HouseholdCase householdCase;
  final PublicCaseItem item;

  /// Funded public cases of [orgCases] that are not closed yet, the ones
  /// waiting longest first.
  static List<DashboardReadyCase> pick(
    List<HouseholdCase> orgCases,
    List<PublicCaseItem> publicItems,
  ) {
    final byId = {for (final c in orgCases) c.id: c};
    final ready = <DashboardReadyCase>[
      for (final item in publicItems)
        if (item.isFunded &&
            !item.publicCase.isClosed &&
            byId[item.id] != null &&
            byId[item.id]!.status.allowedNext.contains(CaseStatus.completed))
          DashboardReadyCase(householdCase: byId[item.id]!, item: item),
    ];
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    ready.sort(
      (a, b) => (a.item.publicCase.publishedAt ?? epoch).compareTo(
        b.item.publicCase.publishedAt ?? epoch,
      ),
    );
    return ready;
  }
}
