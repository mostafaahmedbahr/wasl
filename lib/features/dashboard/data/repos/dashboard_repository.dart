import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';

/// Cases snapshot returned for the charity dashboard.
class DashboardSource {
  const DashboardSource({required this.cases, this.truncated = false});

  final List<HouseholdCase> cases;

  /// `true` when the organization has more cases than [maxCases].
  final bool truncated;
}

/// Data contract for the charity dashboard feature (DASH-1).
///
/// Failures are [CaseFailure]s with the codes mapped by `casesError`.
abstract interface class DashboardRepository {
  Future<DashboardSource> organizationCases();
}
