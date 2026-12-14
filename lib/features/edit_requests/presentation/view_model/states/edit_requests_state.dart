import 'package:flutter/foundation.dart';

import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/utils/list_load_status.dart';

/// Which lists the screen shows: a charity's incoming and sent requests, or
/// the app admin's overdue queue.
enum EditRequestsMode { charity, admin }

@immutable
class EditRequestsState {
  const EditRequestsState({
    this.status = ListLoadStatus.loading,
    this.incoming = const [],
    this.sent = const [],
    this.overdue = const [],
    this.busyIds = const {},
    this.errorCode,
  });

  final ListLoadStatus status;
  final List<EditRequest> incoming;
  final List<EditRequest> sent;
  final List<EditRequest> overdue;

  /// Requests with a decision being saved.
  final Set<String> busyIds;
  final String? errorCode;

  int get pendingIncoming => incoming.where((r) => r.isPending).length;

  EditRequestsState copyWith({
    ListLoadStatus? status,
    List<EditRequest>? incoming,
    List<EditRequest>? sent,
    List<EditRequest>? overdue,
    Set<String>? busyIds,
    String? errorCode,
    bool clearError = false,
  }) {
    return EditRequestsState(
      status: status ?? this.status,
      incoming: incoming ?? this.incoming,
      sent: sent ?? this.sent,
      overdue: overdue ?? this.overdue,
      busyIds: busyIds ?? this.busyIds,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
    );
  }
}
