import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/backend_enum.dart';
import 'package:wasl/core/utils/date_parsing.dart';

/// What a report is about (REP-1): the published case, or its charity.
enum AbuseReportTarget implements BackendEnum {
  publicCase('case'),
  charity('charity');

  const AbuseReportTarget(this.backendValue);

  @override
  final String backendValue;

  static AbuseReportTarget fromBackend(Object? raw) =>
      enumFromBackend(values, raw, fallback: publicCase);
}

/// Closed list of reasons (REP-1).
enum AbuseReportReason implements BackendEnum {
  fraud('fraud'),
  fakeCase('fake_case'),
  duplicate('duplicate'),
  inappropriate('inappropriate'),
  other('other');

  const AbuseReportReason(this.backendValue);

  @override
  final String backendValue;

  static AbuseReportReason fromBackend(Object? raw) =>
      enumFromBackend(values, raw, fallback: other);
}

/// `open` until the app admin decides once (REP-5).
enum AbuseReportStatus implements BackendEnum {
  open('open'),
  resolved('resolved'),
  dismissed('dismissed');

  const AbuseReportStatus(this.backendValue);

  @override
  final String backendValue;

  bool get isOpen => this == open;

  static AbuseReportStatus fromBackend(Object? raw) =>
      enumFromBackend(values, raw, fallback: open);
}

/// `abuseReports/{reporterUid}_{targetType}_{targetId}` (docs v1.11).
///
/// The case title and charity name are copies taken when the report was
/// sent (REP-3), so the admin can read it after the case changes or closes.
@immutable
class AbuseReport {
  const AbuseReport({
    required this.id,
    required this.reporterUid,
    required this.reporterName,
    required this.target,
    required this.targetId,
    required this.caseId,
    required this.caseTitle,
    required this.orgId,
    required this.orgName,
    required this.reason,
    required this.status,
    this.details = '',
    this.createdAt,
    this.reviewedByUid,
    this.reviewedAt,
    this.resolutionNote,
  });

  static const String collection = 'abuseReports';

  static const int detailsMax = 500;

  /// Details are required with [AbuseReportReason.other] (REP-1).
  static const int otherDetailsMin = 10;
  static const int noteMin = 3;
  static const int noteMax = 300;

  final String id;
  final String reporterUid;
  final String reporterName;
  final AbuseReportTarget target;
  final String targetId;
  final String caseId;
  final String caseTitle;
  final String orgId;
  final String orgName;
  final AbuseReportReason reason;
  final String details;
  final AbuseReportStatus status;
  final DateTime? createdAt;
  final String? reviewedByUid;
  final DateTime? reviewedAt;
  final String? resolutionNote;

  /// One report per donor per target (REP-2).
  static String idFor({
    required String reporterUid,
    required AbuseReportTarget target,
    required String targetId,
  }) => '${reporterUid}_${target.backendValue}_$targetId';

  /// `null` when [details] fits [reason], otherwise `invalid_details`.
  static String? detailsError(AbuseReportReason reason, String details) {
    final length = details.trim().length;
    if (length > detailsMax) return 'invalid_details';
    if (reason == AbuseReportReason.other && length < otherDetailsMin) {
      return 'invalid_details';
    }
    return null;
  }

  static bool isValidNote(String note) {
    final length = note.trim().length;
    return length >= noteMin && length <= noteMax;
  }

  factory AbuseReport.fromMap(String id, Map<String, dynamic> map) {
    String text(String key) => (map[key] as String? ?? '').trim();
    final note = text('resolutionNote');
    final reviewer = text('reviewedByUid');
    return AbuseReport(
      id: id,
      reporterUid: text('reporterUid'),
      reporterName: text('reporterName'),
      target: AbuseReportTarget.fromBackend(map['targetType']),
      targetId: text('targetId'),
      caseId: text('caseId'),
      caseTitle: text('caseTitle'),
      orgId: text('orgId'),
      orgName: text('orgName'),
      reason: AbuseReportReason.fromBackend(map['reason']),
      details: text('details'),
      status: AbuseReportStatus.fromBackend(map['status']),
      createdAt: parseFlexibleDate(map['createdAt']),
      reviewedByUid: reviewer.isEmpty ? null : reviewer,
      reviewedAt: parseFlexibleDate(map['reviewedAt']),
      resolutionNote: note.isEmpty ? null : note,
    );
  }

  AbuseReport decided(AbuseReportStatus decision, String note) => AbuseReport(
    id: id,
    reporterUid: reporterUid,
    reporterName: reporterName,
    target: target,
    targetId: targetId,
    caseId: caseId,
    caseTitle: caseTitle,
    orgId: orgId,
    orgName: orgName,
    reason: reason,
    details: details,
    status: decision,
    createdAt: createdAt,
    reviewedByUid: reviewedByUid,
    reviewedAt: DateTime.now(),
    resolutionNote: note,
  );
}

/// What the donor fills in the report sheet.
@immutable
class AbuseReportDraft {
  const AbuseReportDraft({
    required this.target,
    required this.reason,
    this.details = '',
  });

  final AbuseReportTarget target;
  final AbuseReportReason reason;
  final String details;
}
