import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/donations/data/models/donation.dart';
import 'package:wasl/features/donations/data/models/donations_page.dart';
import 'package:wasl/features/donations/data/repos/donations_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableDonationsRepository implements DonationsRepository {
  const UnavailableDonationsRepository();

  static const _failure = DonationFailure('firebase_unavailable');

  @override
  Future<DonationsPage> organizationDonations({
    required DonationStatus status,
    Object? after,
    int limit = 20,
  }) async => throw _failure;

  @override
  Future<DonationsPage> myDonations({Object? after, int limit = 20}) async =>
      throw _failure;

  @override
  Future<int> pendingCount() async => throw _failure;

  @override
  Future<String> confirm(Donation donation) async => throw _failure;

  @override
  Future<String> reject(Donation donation, String reason) async =>
      throw _failure;
}
