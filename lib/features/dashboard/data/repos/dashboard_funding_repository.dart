import 'package:wasl/core/cases/data/models/public_case_item.dart';

/// Reads what the charity's published cases have collected, for the
/// dashboard's "Ready to deliver" card.
abstract interface class DashboardFundingRepository {
  /// The published or paused public cases of [orgId] with their funding.
  /// Returns an empty list when they cannot be read: the card is a hint,
  /// never a reason to fail the dashboard.
  Future<List<PublicCaseItem>> openPublicCases(String orgId);
}
