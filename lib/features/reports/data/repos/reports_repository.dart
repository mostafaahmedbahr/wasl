import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';

/// The cases a report is computed from.
class ReportSource {
  const ReportSource({required this.cases, this.truncated = false});

  final List<HouseholdCase> cases;

  /// `true` when the organization has more cases than were read; the report
  /// then covers the newest ones only.
  final bool truncated;
}

/// Reads the signed-in organization's cases for its reports.
///
/// Failures are [CaseFailure]s with the codes listed in `casesError`.
abstract interface class ReportsRepository {
  Future<ReportSource> organizationCases();
}
