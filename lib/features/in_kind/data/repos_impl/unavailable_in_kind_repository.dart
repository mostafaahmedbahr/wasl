import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/features/in_kind/data/models/in_kind_offer_draft.dart';
import 'package:wasl/features/in_kind/data/repos/in_kind_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableInKindRepository implements InKindRepository {
  const UnavailableInKindRepository();

  static Never _fail() => throw const InKindFailure('firebase_unavailable');

  @override
  Future<InKindOffer> create(InKindOfferDraft draft) async => _fail();

  @override
  Future<List<InKindOffer>> myOffers() async => _fail();

  @override
  Future<InKindOffer> cancel(InKindOffer offer) async => _fail();

  @override
  Future<InKindContact?> lastContact() async => null;

  @override
  Future<List<InKindOffer>> available() async => _fail();

  @override
  Future<List<InKindOffer>> claimed() async => _fail();

  @override
  Future<String> myOrgId() async => _fail();

  @override
  Future<InKindOffer> claim(
    InKindOffer offer,
    InKindClaimDetails details,
  ) async => _fail();

  @override
  Future<InKindClaimDetails?> lastClaimDetails() async => null;

  @override
  Future<InKindClaimer> claimerOf(InKindOffer offer) async => _fail();

  @override
  Future<InKindOffer> release(InKindOffer offer) async => _fail();

  @override
  Future<InKindOffer> markReceived(InKindOffer offer) async => _fail();

  @override
  Future<InKindContact> contactOf(InKindOffer offer) async => _fail();
}
