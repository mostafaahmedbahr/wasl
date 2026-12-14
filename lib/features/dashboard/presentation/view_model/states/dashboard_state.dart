import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/dashboard/data/models/dashboard_ready_case.dart';
import 'package:wasl/features/dashboard/data/models/dashboard_summary.dart';

@immutable
class DashboardState {
  const DashboardState({
    this.status = ListLoadStatus.loading,
    this.summary,
    this.truncated = false,
    this.isPartial = false,
    this.readyToDeliver = const [],
    this.pendingEditRequests = 0,
    this.errorCode,
  });

  final ListLoadStatus status;
  final DashboardSummary? summary;
  final bool truncated;

  /// `true` while older cases are still loading in the background.
  final bool isPartial;

  /// Fully funded cases still waiting for the aid to reach the family.
  final List<DashboardReadyCase> readyToDeliver;

  /// Edit requests from other charities awaiting this charity's decision.
  final int pendingEditRequests;

  /// Why the load failed (see `casesError`).
  final String? errorCode;

  DashboardState copyWith({
    ListLoadStatus? status,
    DashboardSummary? summary,
    bool? truncated,
    bool? isPartial,
    List<DashboardReadyCase>? readyToDeliver,
    int? pendingEditRequests,
    String? errorCode,
    bool clearError = false,
  }) {
    return DashboardState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      truncated: truncated ?? this.truncated,
      isPartial: isPartial ?? this.isPartial,
      readyToDeliver: readyToDeliver ?? this.readyToDeliver,
      pendingEditRequests: pendingEditRequests ?? this.pendingEditRequests,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
    );
  }
}
