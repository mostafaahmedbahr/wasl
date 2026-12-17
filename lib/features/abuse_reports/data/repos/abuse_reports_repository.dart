import 'package:wasl/features/abuse_reports/data/models/abuse_report.dart';

/// Abuse reports (docs v1.11). Donors send and read their own; the app
/// admin lists and decides them. Failures are `AbuseReportFailure`s.
abstract interface class AbuseReportsRepository {
  /// The signed-in donor's reports from the published case [caseId], keyed
  /// by target; a target they have not reported is absent.
  Future<Map<AbuseReportTarget, AbuseReport>> myReports({
    required String caseId,
    required String orgId,
  });

  /// Sends a report about the case [caseId] or its charity. The case title
  /// and charity are copied from `publicCases/{caseId}` (REP-3).
  /// [reporterName] is the donor's `users/{uid}.displayName`.
  Future<AbuseReport> submit({
    required String caseId,
    required String reporterName,
    required AbuseReportDraft draft,
  });

  /// App admin: the newest reports, every status.
  Future<List<AbuseReport>> latest({int limit = 200});

  /// App admin: closes an open report as resolved or dismissed (REP-5).
  Future<void> decide(String reportId, AbuseReportStatus decision, String note);
}
