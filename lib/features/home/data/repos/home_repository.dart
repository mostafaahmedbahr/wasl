import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/core/donations/data/models/donation.dart';

/// Live data for the donor's home (HOME-1). Stream errors are `Failure`s.
abstract interface class HomeRepository {
  /// The signed-in donor's newest [limit] donations.
  Stream<List<Donation>> watchMyDonations({int limit = 100});

  /// The public cases among [ids], with what they collected.
  Stream<Map<String, PublicCaseItem>> watchCases(List<String> ids);
}
