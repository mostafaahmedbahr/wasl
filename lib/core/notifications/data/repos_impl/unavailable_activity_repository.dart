import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/notifications/data/repos/activity_repository.dart';

/// Fallback used when Firebase could not be initialized: no live feeds.
class UnavailableActivityRepository implements ActivityRepository {
  const UnavailableActivityRepository();

  @override
  Stream<List<Donation>> pendingDonations() => const Stream.empty();

  @override
  Stream<List<Donation>> myDonations() => const Stream.empty();

  @override
  Stream<Set<String>> completedCases(List<String> caseIds) =>
      const Stream.empty();

  @override
  Stream<String?> charityStatus() => const Stream.empty();

  @override
  Stream<List<EditRequest>> incomingEditRequests() => const Stream.empty();

  @override
  Stream<List<EditRequest>> sentEditRequests() => const Stream.empty();

  @override
  Stream<List<InKindOffer>> myInKindOffers() => const Stream.empty();

  @override
  Stream<List<InKindOffer>> openInKindOffers() => const Stream.empty();
}
