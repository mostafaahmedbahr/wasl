import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/features/donations/data/models/donations_page.dart';

/// A charity's donation inbox and its manual review (DONOR-3, DONOR-8..10).
///
/// There are no Cloud Functions: the decision is written from the app and
/// `firestore.rules` re-checks it. Failures are [DonationFailure]s.
abstract interface class DonationsRepository {
  /// Donations to the signed-in charity's cases in [status]. Pending ones
  /// come oldest first (first in, first reviewed); the rest newest first.
  Future<DonationsPage> organizationDonations({
    required DonationStatus status,
    Object? after,
    int limit = 20,
  });

  /// The signed-in donor's newest [limit] donations, live: a charity's
  /// decision shows at once (DONOR-13).
  Stream<List<Donation>> watchMyDonations({int limit = 20});

  /// How many donations wait for the charity's review.
  Future<int> pendingCount();

  /// Marks [donation] confirmed and adds its amount to the case's
  /// `caseFunding` in one transaction. Throws `already_reviewed` when it is
  /// no longer pending. Returns the reviewer's uid.
  Future<String> confirm(Donation donation);

  /// Marks [donation] rejected with [reason] (3–300 characters); the
  /// collected amount does not change. Returns the reviewer's uid.
  Future<String> reject(Donation donation, String reason);
}

/// Bounds of a rejection reason, shared by the form and the rules.
abstract final class DonationRejectReason {
  static const int minLength = 3;
  static const int maxLength = 300;

  static bool isValid(String reason) {
    final length = reason.trim().length;
    return length >= minLength && length <= maxLength;
  }
}
