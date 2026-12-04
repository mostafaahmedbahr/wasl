import 'package:flutter/foundation.dart';

import 'package:wasl/features/aid_records/data/models/aid_record_draft.dart';

/// The aid section of a case's details screen.
@immutable
class AidRecordsState {
  AidRecordsState({AidHistory? history, this.isLoading = false, this.errorCode})
    : history = history ?? AidHistory.empty;

  final AidHistory history;
  final bool isLoading;

  /// Why the last read failed (see `caseManageError`).
  final String? errorCode;
}
