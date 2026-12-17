import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/admin/data/models/platform_stats.dart';

/// The admin overview tab: the latest [stats] and how loading went. Stats
/// already shown stay on screen while a refresh runs or fails.
@immutable
class AdminOverviewState {
  const AdminOverviewState({
    this.status = ListLoadStatus.loading,
    this.stats,
    this.errorCode,
  });

  final ListLoadStatus status;
  final PlatformStats? stats;

  /// Why the last load failed (see `adminError`).
  final String? errorCode;

  bool get isLoading => status == ListLoadStatus.loading;

  AdminOverviewState copyWith({
    ListLoadStatus? status,
    PlatformStats? stats,
    String? errorCode,
    bool clearError = false,
  }) {
    return AdminOverviewState(
      status: status ?? this.status,
      stats: stats ?? this.stats,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
    );
  }
}
