import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';

/// Live Firestore feeds the notification center watches. Each stream reads
/// its documents once and then only what changes.
abstract interface class ActivityRepository {
  /// The charity's donations waiting for review, oldest first. Drives the
  /// donations badge and the "new donation" alerts.
  Stream<List<Donation>> pendingDonations();

  /// The donor's latest donations, newest first. Drives the
  /// "confirmed / rejected" alerts.
  Stream<List<Donation>> myDonations();

  /// Which of [caseIds] were closed as completed (aid delivered, HH-9).
  /// Drives the donor's "aid delivered" alert for cases they gave to.
  Stream<Set<String>> completedCases(List<String> caseIds);

  /// The charity account's review status (`pending` / `approved` /
  /// `rejected`).
  Stream<String?> charityStatus();

  /// Edit requests other charities sent this charity that wait for its
  /// decision (docs v1.9).
  Stream<List<EditRequest>> incomingEditRequests();

  /// Edit requests this charity sent, with their answers.
  Stream<List<EditRequest>> sentEditRequests();

  /// Donor: their in-kind offers, newest first. Drives the "a charity
  /// claimed / received your donation" alerts (INK-8).
  Stream<List<InKindOffer>> myInKindOffers();

  /// Charity: open in-kind offers of its governorate. Drives the "new
  /// in-kind donation near you" alert (INK-8).
  Stream<List<InKindOffer>> openInKindOffers();
}
