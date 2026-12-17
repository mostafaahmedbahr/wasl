import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/cases/data/services/case_org_resolver.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/in_kind/data/services/in_kind_org.dart';
import 'package:wasl/core/notifications/data/repos/activity_repository.dart';
import 'package:wasl/core/utils/combine_latest.dart';

/// Snapshot listeners on `donations` and the user's own profile. The
/// queries match the read rules and use the existing composite indexes
/// `(orgId, status, createdAt)` and `(donorUid, createdAt desc)`.
class FirebaseActivityRepository implements ActivityRepository {
  const FirebaseActivityRepository(
    this._auth,
    this._firestore,
    this._orgResolver,
    this._inKindOrg,
  );

  /// Enough for the badge ("99+") without reading an unbounded list.
  static const int pendingLimit = 100;
  static const int myDonationsLimit = 30;

  /// Firestore's limit for `whereIn`.
  static const int _whereInLimit = 30;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CaseOrgResolver _orgResolver;
  final InKindOrgResolver _inKindOrg;

  @override
  Stream<List<Donation>> pendingDonations() async* {
    final user = _auth.currentUser;
    if (user == null) return;
    final orgId = await _orgResolver.ownerOrgIdOf(user);
    yield* _firestore
        .collection('donations')
        .where('orgId', isEqualTo: orgId)
        .where('status', isEqualTo: DonationStatus.pendingReview.backendValue)
        .orderBy('createdAt')
        .limit(pendingLimit)
        .snapshots()
        .map(_donations);
  }

  @override
  Stream<List<Donation>> myDonations() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();
    return _firestore
        .collection('donations')
        .where('donorUid', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .limit(myDonationsLimit)
        .snapshots()
        .map(_donations);
  }

  @override
  Stream<Set<String>> completedCases(List<String> caseIds) {
    final ids = caseIds.toSet().toList(growable: false);
    if (ids.isEmpty) return Stream.value(const <String>{});
    // publicCases is public, so a donor may read any case by id.
    return combineLatestList([
      for (var i = 0; i < ids.length; i += _whereInLimit)
        _firestore
            .collection('publicCases')
            .where(
              FieldPath.documentId,
              whereIn: ids.sublist(i, (i + _whereInLimit).clamp(0, ids.length)),
            )
            .snapshots(),
    ]).map(
      (snapshots) => {
        for (final snapshot in snapshots)
          for (final doc in snapshot.docs)
            if (PublicCase.fromMap(doc.id, doc.data()).isCompleted) doc.id,
      },
    );
  }

  /// Filters match the editRequests read rule (owner or requester org).
  @override
  Stream<List<EditRequest>> incomingEditRequests() async* {
    final user = _auth.currentUser;
    if (user == null) return;
    final orgId = await _orgResolver.ownerOrgIdOf(user);
    yield* _firestore
        .collection('editRequests')
        .where('ownerOrgId', isEqualTo: orgId)
        .where('status', isEqualTo: EditRequestStatus.newRequest.backendValue)
        .limit(pendingLimit)
        .snapshots()
        .map(_editRequests);
  }

  @override
  Stream<List<EditRequest>> sentEditRequests() async* {
    final user = _auth.currentUser;
    if (user == null) return;
    final orgId = await _orgResolver.ownerOrgIdOf(user);
    yield* _firestore
        .collection('editRequests')
        .where('requesterOrgId', isEqualTo: orgId)
        .limit(pendingLimit)
        .snapshots()
        .map(_editRequests);
  }

  static List<EditRequest> _editRequests(
    QuerySnapshot<Map<String, dynamic>> s,
  ) => [for (final doc in s.docs) EditRequest.fromMap(doc.id, doc.data())];

  @override
  Stream<String?> charityStatus() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();
    return _firestore.collection('users').doc(user.uid).snapshots().map((doc) {
      final org = doc.data()?['organizationProfile'];
      return org is Map ? org['status'] as String? : null;
    });
  }

  @override
  Stream<List<InKindOffer>> myInKindOffers() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();
    // Equality only (no composite index); sorted here.
    return _firestore
        .collection(InKindOffer.collection)
        .where('donorUid', isEqualTo: user.uid)
        .limit(pendingLimit)
        .snapshots()
        .map(_offers);
  }

  @override
  Stream<List<InKindOffer>> openInKindOffers() async* {
    final org = await _inKindOrg.current();
    if (!org.isApproved) return;
    yield* _firestore
        .collection(InKindOffer.collection)
        .where('governorate', isEqualTo: org.governorate)
        .where('status', isEqualTo: InKindStatus.open.backendValue)
        .limit(pendingLimit)
        .snapshots()
        .map(_offers);
  }

  static List<InKindOffer> _offers(QuerySnapshot<Map<String, dynamic>> s) => [
    // Local echoes carry no server time yet; they come again once
    // written.
    for (final doc in s.docs)
      if (doc.data()['createdAt'] != null)
        InKindOffer.fromMap(doc.id, doc.data()),
  ]..sort(InKindOffer.newestFirst);

  static List<Donation> _donations(QuerySnapshot<Map<String, dynamic>> s) => [
    // Skip local echoes without a server time; they arrive again once
    // written, with createdAt set.
    for (final doc in s.docs)
      if (doc.data()['createdAt'] != null) Donation.fromMap(doc.id, doc.data()),
  ];
}
