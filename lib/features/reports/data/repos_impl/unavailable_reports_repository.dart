import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/reports/data/repos/reports_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableReportsRepository implements ReportsRepository {
  const UnavailableReportsRepository();

  @override
  Future<ReportSource> organizationCases() async =>
      throw const CaseFailure('firebase_unavailable');
}
