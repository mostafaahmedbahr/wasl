import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/abuse_reports/data/models/abuse_report.dart';

enum AbuseReportNoticeKind { resolved, dismissed, charitySuspended, failed }

/// A one-off toast request; [id] grows so the same notice twice still
/// reaches the listener.
@immutable
class AbuseReportNotice {
  const AbuseReportNotice({
    required this.id,
    required this.kind,
    this.subject = '',
    this.errorCode,
  });

  final int id;
  final AbuseReportNoticeKind kind;

  /// The case title or charity name the notice is about.
  final String subject;

  /// Set for [AbuseReportNoticeKind.failed]: a `reportError` or
  /// `adminError` code.
  final String? errorCode;
}

/// The app admin's reports screen.
@immutable
class AdminAbuseReportsState {
  const AdminAbuseReportsState({
    this.status = ListLoadStatus.loading,
    this.items = const [],
    this.errorCode,
    this.busyIds = const <String>{},
    this.suspendedOrgIds = const <String>{},
    this.notice,
  });

  final ListLoadStatus status;
  final List<AbuseReport> items;
  final String? errorCode;

  /// Reports with a decision or suspension in flight.
  final Set<String> busyIds;

  /// Charities suspended from this screen, so their button disappears.
  final Set<String> suspendedOrgIds;
  final AbuseReportNotice? notice;

  bool isBusy(String reportId) => busyIds.contains(reportId);

  int countOf(AbuseReportStatus status) =>
      items.where((report) => report.status == status).length;

  AdminAbuseReportsState copyWith({
    ListLoadStatus? status,
    List<AbuseReport>? items,
    String? errorCode,
    bool clearError = false,
    Set<String>? busyIds,
    Set<String>? suspendedOrgIds,
    AbuseReportNotice? notice,
  }) {
    return AdminAbuseReportsState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
      busyIds: busyIds ?? this.busyIds,
      suspendedOrgIds: suspendedOrgIds ?? this.suspendedOrgIds,
      notice: notice ?? this.notice,
    );
  }
}
