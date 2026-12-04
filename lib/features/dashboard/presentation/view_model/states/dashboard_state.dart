import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/dashboard/data/models/dashboard_summary.dart';

@immutable
class DashboardState {
  const DashboardState({
    this.status = ListLoadStatus.loading,
    this.summary,
    this.truncated = false,
    this.errorCode,
  });

  final ListLoadStatus status;
  final DashboardSummary? summary;
  final bool truncated;

  /// Why the load failed (see `casesError`).
  final String? errorCode;

  DashboardState copyWith({
    ListLoadStatus? status,
    DashboardSummary? summary,
    bool? truncated,
    String? errorCode,
    bool clearError = false,
  }) {
    return DashboardState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      truncated: truncated ?? this.truncated,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
    );
  }
}
