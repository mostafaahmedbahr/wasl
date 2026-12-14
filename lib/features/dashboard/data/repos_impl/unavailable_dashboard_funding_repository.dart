import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/features/dashboard/data/repos/dashboard_funding_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableDashboardFundingRepository
    implements DashboardFundingRepository {
  const UnavailableDashboardFundingRepository();

  @override
  Future<List<PublicCaseItem>> openPublicCases(String orgId) async => const [];
}
