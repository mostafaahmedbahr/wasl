import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/utils/list_load_status.dart';

enum AdminNoticeKind {
  charityApproved,
  charityRejected,
  userSuspended,
  userReactivated,
  updateFailed,
}

/// A one-off toast request. The view turns it into text; [id] grows with
/// every notice so the same notice twice still reaches the listener.
@immutable
class AdminNotice {
  const AdminNotice({
    required this.id,
    required this.kind,
    this.subject = '',
    this.errorCode,
  });

  final int id;
  final AdminNoticeKind kind;

  /// The charity or account name the notice is about.
  final String subject;

  /// Set for [AdminNoticeKind.updateFailed].
  final String? errorCode;

  bool get isError => kind == AdminNoticeKind.updateFailed;
}

/// Shared state of the admin list screens: the loaded [items], which rows
/// have a change in flight ([busyIds]) and the latest toast [notice].
@immutable
class AdminListState<T> {
  const AdminListState({
    this.status = ListLoadStatus.loading,
    this.items = const [],
    this.errorCode,
    this.busyIds = const <String>{},
    this.notice,
  });

  final ListLoadStatus status;
  final List<T> items;

  /// Why the last load failed (see `adminError`).
  final String? errorCode;
  final Set<String> busyIds;
  final AdminNotice? notice;

  bool get isLoading => status == ListLoadStatus.loading;
  bool get hasFailed => status == ListLoadStatus.failure;
  bool isBusy(String id) => busyIds.contains(id);

  AdminListState<T> copyWith({
    ListLoadStatus? status,
    List<T>? items,
    String? errorCode,
    bool clearError = false,
    Set<String>? busyIds,
    AdminNotice? notice,
  }) {
    return AdminListState<T>(
      status: status ?? this.status,
      items: items ?? this.items,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
      busyIds: busyIds ?? this.busyIds,
      notice: notice ?? this.notice,
    );
  }
}

/// A case row in the admin list, with its charity's display name resolved.
@immutable
class AdminCaseRow {
  const AdminCaseRow({required this.householdCase, this.charityName});

  final HouseholdCase householdCase;

  /// `null` when the owning charity is not a charity account (staff org).
  final String? charityName;
}
