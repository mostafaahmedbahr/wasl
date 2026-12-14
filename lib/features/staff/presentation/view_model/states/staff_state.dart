import 'package:flutter/foundation.dart';

import 'package:wasl/core/auth/data/models/org_membership.dart';
import 'package:wasl/core/utils/list_load_status.dart';

@immutable
class StaffState {
  const StaffState({
    this.status = ListLoadStatus.loading,
    this.members = const [],
    this.busyIds = const {},
    this.errorCode,
    this.actionErrorCode,
    this.actionSerial = 0,
  });

  final ListLoadStatus status;
  final List<OrgMembership> members;

  /// Members with a change on its way.
  final Set<String> busyIds;

  /// Why the list failed to load.
  final String? errorCode;

  /// Why the last change failed; [actionSerial] grows on each change result.
  final String? actionErrorCode;
  final int actionSerial;

  bool isBusy(String uid) => busyIds.contains(uid);

  StaffState copyWith({
    ListLoadStatus? status,
    List<OrgMembership>? members,
    Set<String>? busyIds,
    String? errorCode,
    String? actionErrorCode,
    bool clearActionError = false,
    int? actionSerial,
  }) => StaffState(
    status: status ?? this.status,
    members: members ?? this.members,
    busyIds: busyIds ?? this.busyIds,
    errorCode: errorCode ?? this.errorCode,
    actionErrorCode: clearActionError
        ? null
        : actionErrorCode ?? this.actionErrorCode,
    actionSerial: actionSerial ?? this.actionSerial,
  );
}
