import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/features/in_kind/data/models/in_kind_offer_draft.dart';

/// In-kind donations (docs v1.10). Failures are `InKindFailure`s.
abstract interface class InKindRepository {
  // ---- Donor ----

  /// Uploads the photos, then writes the offer and its private contact in
  /// one batch (INK-1, INK-2).
  Future<InKindOffer> create(InKindOfferDraft draft);

  /// The donor's own offers, newest first.
  Future<List<InKindOffer>> myOffers();

  /// INK-6.
  Future<InKindOffer> cancel(InKindOffer offer);

  /// The contact of the donor's latest offer, to fill the next form
  /// (the profile keeps only the phone's last 4 digits, REG-3). Null when
  /// there is none or it cannot be read.
  Future<InKindContact?> lastContact();

  // ---- Charity ----

  /// Offers of the charity's governorate it may claim now, newest first:
  /// open ones and other charities' lapsed claims (INK-3, INK-11, INK-12).
  Future<List<InKindOffer>> available();

  /// Offers this charity claimed or received, newest first.
  Future<List<InKindOffer>> claimed();

  /// The charity this account acts for, to tell its own claims apart.
  Future<String> myOrgId();

  /// First come, first served, in a transaction (INK-4). Writes
  /// `private/claimer` with [details] for the donor (INK-10).
  /// `already_claimed` when another charity holds it, `claim_limit` when
  /// this charity used its claims on it (INK-12), `no_contact_phone` when
  /// its profile has no public phone for the donor (INK-10).
  Future<InKindOffer> claim(InKindOffer offer, InKindClaimDetails details);

  /// The contact name this charity gave on its latest claim, to fill the
  /// next one. Null when there is none or it cannot be read.
  Future<InKindClaimDetails?> lastClaimDetails();

  /// The profile of the charity holding the claim; for the donor and that
  /// charity (INK-10).
  Future<InKindClaimer> claimerOf(InKindOffer offer);

  /// Gives the claim back (INK-5).
  Future<InKindOffer> release(InKindOffer offer);

  /// Final (INK-5).
  Future<InKindOffer> markReceived(InKindOffer offer);

  /// The donor's contact; for the donor and the charity holding the claim.
  Future<InKindContact> contactOf(InKindOffer offer);
}
