import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/dashboard/data/repos/dashboard_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableDashboardRepository implements DashboardRepository {
  const UnavailableDashboardRepository();

  @override
  Future<DashboardSource> organizationCases() async =>
      throw const CaseFailure('firebase_unavailable');
}
