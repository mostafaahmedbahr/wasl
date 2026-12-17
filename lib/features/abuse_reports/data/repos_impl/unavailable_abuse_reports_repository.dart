import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/abuse_reports/data/models/abuse_report.dart';
import 'package:wasl/features/abuse_reports/data/repos/abuse_reports_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableAbuseReportsRepository implements AbuseReportsRepository {
  const UnavailableAbuseReportsRepository();

  static const _failure = AbuseReportFailure('firebase_unavailable');

  @override
  Future<Map<AbuseReportTarget, AbuseReport>> myReports({
    required String caseId,
    required String orgId,
  }) async => throw _failure;

  @override
  Future<AbuseReport> submit({
    required String caseId,
    required String reporterName,
    required AbuseReportDraft draft,
  }) async => throw _failure;

  @override
  Future<List<AbuseReport>> latest({int limit = 200}) async => throw _failure;

  @override
  Future<void> decide(
    String reportId,
    AbuseReportStatus decision,
    String note,
  ) async => throw _failure;
}
