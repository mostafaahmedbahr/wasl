import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/home/data/repos/home_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableHomeRepository implements HomeRepository {
  const UnavailableHomeRepository();

  @override
  Stream<List<Donation>> watchMyDonations({int limit = 100}) =>
      Stream.error(const DonationFailure('firebase_unavailable'));

  @override
  Stream<Map<String, PublicCaseItem>> watchCases(List<String> ids) =>
      Stream.error(const DonationFailure('firebase_unavailable'));
}
