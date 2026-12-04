import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/public_case.dart';

/// A published case with what it has collected so far.
@immutable
class PublicCaseItem {
  const PublicCaseItem({
    required this.publicCase,
    this.funding = CaseFunding.none,
  });

  final PublicCase publicCase;
  final CaseFunding funding;

  String get id => publicCase.id;
  num get remaining => funding.remainingOf(publicCase.requiredAmount);
  double get progress => funding.progressOf(publicCase.requiredAmount);
  bool get isFunded => funding.isFunded(publicCase.requiredAmount);

  /// Published and still short of the amount (docs 02: acceptingDonations).
  bool get acceptsDonations => publicCase.isPublished && !isFunded;
}

/// One page of published cases, newest first.
@immutable
class PublicCasesPage {
  const PublicCasesPage({
    required this.items,
    this.cursor,
    this.hasMore = false,
  });

  final List<PublicCaseItem> items;
  final Object? cursor;
  final bool hasMore;
}
