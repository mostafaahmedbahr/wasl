import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';

/// The case on screen. [householdCase] may be the copy handed over by the
/// list while the fresh read is still [isLoading].
@immutable
class CaseDetailsState {
  const CaseDetailsState({
    this.householdCase,
    this.isLoading = false,
    this.errorCode,
  });

  final HouseholdCase? householdCase;
  final bool isLoading;

  /// Why the last read failed (see `casesError`).
  final String? errorCode;

  bool get hasCase => householdCase != null;
}
