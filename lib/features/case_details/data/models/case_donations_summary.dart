import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/public_case.dart';

/// The case's public copy (when published) and what confirmed donations
/// collected, for the charity's details screen (DONOR-14).
@immutable
class CaseDonationsSummary {
  const CaseDonationsSummary({
    this.publicCase,
    this.funding = CaseFunding.none,
  });

  static const CaseDonationsSummary none = CaseDonationsSummary();

  final PublicCase? publicCase;
  final CaseFunding funding;

  num get requiredAmount => publicCase?.requiredAmount ?? 0;

  /// Published (or paused) and collected the whole amount.
  bool get isFunded =>
      publicCase != null &&
      !publicCase!.isClosed &&
      funding.isFunded(publicCase!.requiredAmount);

  bool get hasPublicCase => publicCase != null;
}
