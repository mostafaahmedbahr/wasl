import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/in_kind/data/services/in_kind_org.dart';
import 'package:wasl/core/services/cloudinary_service.dart';
import 'package:wasl/features/in_kind/data/models/in_kind_offer_draft.dart';
import 'package:wasl/features/in_kind/data/repos/in_kind_repository.dart';

/// `inKindOffers/{id}` + `private/contact`, guarded by the rules of docs
/// v1.10. Queries use equality filters only (no composite index) and are
/// sorted here. Status changes run in transactions that read the offer
/// first, so a lost race says why instead of a bare permission error.
class FirebaseInKindRepository implements InKindRepository {
  const FirebaseInKindRepository(
    this._auth,
    this._firestore,
    this._org,
    this._uploader,
  );

  static const int _limit = 200;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final InKindOrgResolver _org;
  final ImageUploader _uploader;

  CollectionReference<Map<String, dynamic>> get _offers =>
      _firestore.collection(InKindOffer.collection);

  DocumentReference<Map<String, dynamic>> _contact(String offerId) => _offers
      .doc(offerId)
      .collection(InKindContact.collection)
      .doc(InKindContact.docId);

  DocumentReference<Map<String, dynamic>> _claimer(String offerId) => _offers
      .doc(offerId)
      .collection(InKindContact.collection)
      .doc(InKindClaimer.docId);

  User _user() {
    final user = _auth.currentUser;
    if (user == null) throw const InKindFailure('not_signed_in');
    return user;
  }

  // ---- Donor ----

  @override
  Future<InKindOffer> create(InKindOfferDraft draft) async {
    final user = _user();

    final photos = <InKindPhoto>[];
    for (final file in draft.photos.take(InKindOffer.maxPhotos)) {
      try {
        final upload = await _uploader.uploadImage(file);
        photos.add(InKindPhoto(url: upload.url, publicId: upload.publicId));
      } on ImageUploadFailure catch (failure) {
        throw InKindFailure(failure.code);
      }
    }

    final now = DateTime.now();
    final offerRef = _offers.doc();
    final quantity = draft.quantity.trim();
    final description = draft.description.trim();
    final address = draft.addressDetails.trim();
    final area = draft.area;
    final offer = <String, dynamic>{
      'donorUid': user.uid,
      'category': draft.category.backendValue,
      'condition': draft.condition.backendValue,
      'title': draft.title.trim(),
      if (quantity.isNotEmpty) 'quantity': quantity,
      if (description.isNotEmpty) 'description': description,
      'photos': [for (final photo in photos) photo.toMap()],
      'governorate': draft.governorate,
      if (area != null && area.isNotEmpty) 'area': area,
      'handover': draft.handover.backendValue,
      'status': InKindStatus.open.backendValue,
    };
    try {
      await (_firestore.batch()
            ..set(offerRef, {
              ...offer,
              'createdAt': FieldValue.serverTimestamp(),
              'updatedAt': FieldValue.serverTimestamp(),
            })
            ..set(_contact(offerRef.id), {
              'donorUid': user.uid,
              'donorName': draft.donorName.trim(),
              'phone': InKindOfferDraft.normalizePhone(draft.phone),
              if (address.isNotEmpty) 'addressDetails': address,
              'createdAt': FieldValue.serverTimestamp(),
            }))
          .commit();
    } on FirebaseException catch (error) {
      throw _failure('create', error, 'in_kind_save_failed');
    }
    return InKindOffer.fromMap(offerRef.id, {...offer, 'createdAt': now});
  }

  @override
  Future<List<InKindOffer>> myOffers() async {
    final user = _user();
    return _list(_offers.where('donorUid', isEqualTo: user.uid));
  }

  @override
  Future<InKindOffer> cancel(InKindOffer offer) {
    _user();
    return _step(offer, (current) {
      if (!current.canCancelAt(DateTime.now())) {
        throw const InKindFailure('offer_closed');
      }
      return (
        {
          'status': InKindStatus.cancelled.backendValue,
          'cancelledAt': FieldValue.serverTimestamp(),
        },
        current.copyWith(
          status: InKindStatus.cancelled,
          cancelledAt: DateTime.now(),
        ),
      );
    });
  }

  @override
  Future<InKindContact?> lastContact() async {
    try {
      final offers = await myOffers();
      return offers.isEmpty ? null : await contactOf(offers.first);
    } on InKindFailure {
      // Only a convenience: the donor types it instead.
      return null;
    }
  }

  // ---- Charity ----

  @override
  Future<List<InKindOffer>> available() async {
    final org = await _approvedOrg();
    final now = DateTime.now();
    // Claimed ones too: a claim lapses by time alone (INK-11), with no
    // write to mark it.
    final offers = await _list(
      _offers
          .where('governorate', isEqualTo: org.governorate)
          .where(
            'status',
            whereIn: [
              InKindStatus.open.backendValue,
              InKindStatus.claimed.backendValue,
            ],
          ),
    );
    // The charity's own lapsed claim stays under «اللي حجزتها».
    return [
      for (final offer in offers)
        if (offer.canBeClaimedBy(org.id, now) && offer.claimedOrgId != org.id)
          offer,
    ];
  }

  @override
  Future<List<InKindOffer>> claimed() async {
    final org = await _org.current();
    return _list(_offers.where('claimedOrgId', isEqualTo: org.id));
  }

  @override
  Future<String> myOrgId() async => (await _org.current()).id;

  @override
  Future<InKindOffer> claim(
    InKindOffer offer,
    InKindClaimDetails details,
  ) async {
    final user = _user();
    final org = await _approvedOrg();
    // INK-10: the profile's public number; the rules compare it as stored.
    final phone = org.contactPhone;
    if (!InKindOfferDraft.isValidPhone(phone) ||
        InKindOfferDraft.normalizePhone(phone) != phone) {
      throw const InKindFailure('no_contact_phone');
    }
    final contactName = details.contactName.trim();
    return _step(
      offer,
      (current) {
        final now = DateTime.now();
        if (current.isClaimedBy(org.id) && !current.isClaimLapsed(now)) {
          return (null, current);
        }
        if (!current.isOpenAt(now)) {
          throw const InKindFailure('already_claimed');
        }
        if (current.claimsUsedUpBy(org.id)) {
          throw const InKindFailure('claim_limit');
        }
        final claims = current.claimsBy(org.id) + 1;
        return (
          {
            'status': InKindStatus.claimed.backendValue,
            'claimedOrgId': org.id,
            'claimedOrgName': org.name,
            'claimedByUid': user.uid,
            'claimedAt': FieldValue.serverTimestamp(),
            // INK-12: a field path, so other charities' counts stay.
            'claimCounts.${org.id}': claims,
          },
          current.copyWith(
            status: InKindStatus.claimed,
            claimedOrgId: org.id,
            claimedOrgName: org.name,
            claimedAt: now,
            claimCounts: {...current.claimCounts, org.id: claims},
          ),
        );
      },
      // INK-10: the charity's profile for the donor, in the same write.
      alsoWrite: (transaction) => transaction.set(_claimer(offer.id), {
        'orgId': org.id,
        'orgName': org.name,
        'nameEn': org.nameEn,
        'about': org.about,
        'phone': phone,
        'contactName': contactName,
        'addressDetails': org.addressDetails,
        'contactEmail': org.contactEmail,
        'websiteUrl': org.websiteUrl,
        'governorate': org.governorate,
        'area': org.area,
        'coordinates': ?org.coordinates,
        'logoUrl': ?org.logoUrl,
        'claimedByUid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  @override
  Future<InKindClaimDetails?> lastClaimDetails() async {
    try {
      final offers = await claimed();
      if (offers.isEmpty) return null;
      final latest = offers.reduce(
        (a, b) =>
            (b.claimedAt ?? DateTime(0)).isAfter(a.claimedAt ?? DateTime(0))
            ? b
            : a,
      );
      final claimer = await claimerOf(latest);
      return InKindClaimDetails(contactName: claimer.contactName);
    } on InKindFailure {
      // Only a convenience: the charity types it instead.
      return null;
    }
  }

  @override
  Future<InKindClaimer> claimerOf(InKindOffer offer) async {
    _user();
    try {
      final data = (await _claimer(offer.id).get()).data();
      final claimer = data == null ? null : InKindClaimer.fromMap(data);
      // A claimer left from a released or lapsed-and-reclaimed claim
      // belongs to another charity.
      if (claimer == null || claimer.orgId != offer.claimedOrgId) {
        throw const InKindFailure('claimer_unavailable');
      }
      return claimer;
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') {
        throw const InKindFailure('claimer_unavailable');
      }
      throw _failure('claimer', error, 'in_kind_load_failed');
    }
  }

  @override
  Future<InKindOffer> release(InKindOffer offer) async {
    final org = await _org.current();
    return _step(offer, (current) {
      _requireOwnClaim(current, org.id);
      return (
        {
          'status': InKindStatus.open.backendValue,
          'claimedOrgId': FieldValue.delete(),
          'claimedOrgName': FieldValue.delete(),
          'claimedByUid': FieldValue.delete(),
          'claimedAt': FieldValue.delete(),
        },
        current.copyWith(status: InKindStatus.open, clearClaim: true),
      );
    });
  }

  @override
  Future<InKindOffer> markReceived(InKindOffer offer) async {
    final user = _user();
    final org = await _org.current();
    return _step(offer, (current) {
      _requireOwnClaim(current, org.id);
      return (
        {
          'status': InKindStatus.received.backendValue,
          'receivedByUid': user.uid,
          'receivedAt': FieldValue.serverTimestamp(),
        },
        current.copyWith(
          status: InKindStatus.received,
          receivedAt: DateTime.now(),
        ),
      );
    });
  }

  @override
  Future<InKindContact> contactOf(InKindOffer offer) async {
    _user();
    try {
      final data = (await _contact(offer.id).get()).data();
      if (data == null) throw const InKindFailure('contact_unavailable');
      return InKindContact.fromMap(data);
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') {
        throw const InKindFailure('contact_unavailable');
      }
      throw _failure('contact', error, 'in_kind_load_failed');
    }
  }

  // ---- Helpers ----

  Future<InKindOrg> _approvedOrg() async {
    final org = await _org.current();
    if (!org.isApproved) throw const InKindFailure('charity_pending');
    return org;
  }

  /// The claimer may still receive or release a lapsed claim (INK-11).
  static void _requireOwnClaim(InKindOffer current, String orgId) {
    if (current.status != InKindStatus.claimed ||
        current.claimedOrgId != orgId) {
      throw const InKindFailure('offer_closed');
    }
  }

  Future<List<InKindOffer>> _list(Query<Map<String, dynamic>> query) async {
    try {
      final snapshot = await query.limit(_limit).get();
      return [
        for (final doc in snapshot.docs)
          InKindOffer.fromMap(doc.id, doc.data()),
      ]..sort(InKindOffer.newestFirst);
    } on FirebaseException catch (error) {
      throw _failure('list', error, 'in_kind_load_failed');
    }
  }

  /// Reads [offer] again in a transaction and writes what [change] returns
  /// for it (`null`: nothing to write), then [alsoWrite] when it wrote.
  /// `updatedAt` is always set.
  Future<InKindOffer> _step(
    InKindOffer offer,
    (Map<String, dynamic>?, InKindOffer) Function(InKindOffer current) change, {
    void Function(Transaction transaction)? alsoWrite,
  }) async {
    final ref = _offers.doc(offer.id);
    try {
      return await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(ref);
        final data = snapshot.data();
        if (data == null) throw const InKindFailure('offer_not_found');
        final (update, result) = change(InKindOffer.fromMap(ref.id, data));
        if (update != null) {
          transaction.update(ref, {
            ...update,
            'updatedAt': FieldValue.serverTimestamp(),
          });
          alsoWrite?.call(transaction);
        }
        return result;
      });
    } on FirebaseException catch (error) {
      throw _failure('update', error, 'in_kind_update_failed');
    }
  }

  static InKindFailure _failure(
    String step,
    FirebaseException error,
    String fallback,
  ) {
    if (kDebugMode) {
      debugPrint('inKindOffers $step: ${error.code} ${error.message}');
    }
    return InKindFailure(
      error.code == 'permission-denied' ? 'permission_denied' : fallback,
    );
  }
}
