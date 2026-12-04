import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/services/case_change_notifier.dart';
import 'package:wasl/core/cases/data/services/case_org_resolver.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/features/donations/data/models/donations_page.dart';
import 'package:wasl/features/donations/data/repos/donations_repository.dart';

/// Firestore-backed donation review, written straight from the app.
///
/// The rules (`firestore.rules`, `donations` + `caseFunding`) accept a
/// confirmation only when the donation goes from `pending_review` to
/// `confirmed` in the same write that raises `caseFunding.collectedAmount` by
/// exactly its amount and names it as `lastDonationId`. The list queries need
/// the `orgId + status + createdAt` indexes in `firestore.indexes.json`.
class FirebaseDonationsRepository implements DonationsRepository {
  const FirebaseDonationsRepository(
    this._auth,
    this._firestore,
    this._orgResolver, [
    this._changes,
  ]);

  static const String _donations = 'donations';
  static const String _caseFunding = 'caseFunding';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CaseOrgResolver _orgResolver;

  /// Tells the cases and dashboard tabs to reload after a confirmation.
  final CaseChangeNotifier? _changes;

  @override
  Future<DonationsPage> organizationDonations({
    required DonationStatus status,
    Object? after,
    int limit = 20,
  }) async {
    final orgId = await _orgId();
    try {
      var query = _orgQuery(orgId)
          .where('status', isEqualTo: status.backendValue)
          .orderBy(
            'createdAt',
            descending: status != DonationStatus.pendingReview,
          )
          .limit(limit);
      if (after is DocumentSnapshot) query = query.startAfterDocument(after);

      final docs = (await query.get()).docs;
      return DonationsPage(
        items: [for (final doc in docs) Donation.fromMap(doc.id, doc.data())],
        cursor: docs.isEmpty ? after : docs.last,
        hasMore: docs.length == limit,
      );
    } on FirebaseException catch (error) {
      _log('organizationDonations', error);
      throw DonationFailure(_code(error, 'donations_load_failed'));
    }
  }

  @override
  Stream<List<Donation>> watchMyDonations({int limit = 20}) {
    final String uid;
    try {
      uid = _uid();
    } on DonationFailure catch (failure) {
      return Stream.error(failure);
    }
    return _firestore
        .collection(_donations)
        .where('donorUid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              Donation.fromMap(doc.id, doc.data()),
          ],
        )
        .handleError((Object error) {
          if (error is FirebaseException) {
            _log('watchMyDonations', error);
            throw DonationFailure(_code(error, 'donations_load_failed'));
          }
          throw error;
        });
  }

  @override
  Future<int> pendingCount() async {
    final orgId = await _orgId();
    try {
      final snapshot = await _orgQuery(orgId)
          .where('status', isEqualTo: DonationStatus.pendingReview.backendValue)
          .count()
          .get();
      return snapshot.count ?? 0;
    } on FirebaseException catch (error) {
      _log('pendingCount', error);
      throw DonationFailure(_code(error, 'donations_load_failed'));
    }
  }

  @override
  Future<String> confirm(Donation donation) async {
    final uid = _uid();
    final donationRef = _firestore.collection(_donations).doc(donation.id);
    try {
      await _firestore.runTransaction<void>((tx) async {
        final current = await _pending(tx, donationRef);
        // The stored values, not the ones on screen, decide the sum.
        final caseId = current['caseId'] as String? ?? '';
        final orgId = current['orgId'] as String? ?? '';
        final amount = current['amount'];
        if (caseId.isEmpty || amount is! num || amount <= 0) {
          throw const DonationFailure('donation_review_failed');
        }

        final fundingRef = _firestore.collection(_caseFunding).doc(caseId);
        final funding = (await tx.get(fundingRef)).data();
        final collected = funding?['collectedAmount'];
        final count = funding?['confirmedCount'];

        tx.update(donationRef, <String, dynamic>{
          'status': DonationStatus.confirmed.backendValue,
          'reviewedByUid': uid,
          'reviewedAt': FieldValue.serverTimestamp(),
        });
        tx.set(fundingRef, <String, dynamic>{
          'orgId': funding?['orgId'] ?? orgId,
          'collectedAmount': (collected is num ? collected : 0) + amount,
          'confirmedCount': (count is int ? count : 0) + 1,
          'lastDonationId': donation.id,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
      _changes?.caseChanged(donation.caseId);
      return uid;
    } on DonationFailure {
      rethrow;
    } on FirebaseException catch (error) {
      _log('confirm', error);
      throw DonationFailure(_code(error, 'donation_review_failed'));
    }
  }

  @override
  Future<String> reject(Donation donation, String reason) async {
    final text = reason.trim();
    if (!DonationRejectReason.isValid(text)) {
      throw const DonationFailure('invalid_reject_reason');
    }
    final uid = _uid();
    final donationRef = _firestore.collection(_donations).doc(donation.id);
    try {
      await _firestore.runTransaction<void>((tx) async {
        await _pending(tx, donationRef);
        tx.update(donationRef, <String, dynamic>{
          'status': DonationStatus.rejected.backendValue,
          'rejectReason': text,
          'reviewedByUid': uid,
          'reviewedAt': FieldValue.serverTimestamp(),
        });
      });
      return uid;
    } on DonationFailure {
      rethrow;
    } on FirebaseException catch (error) {
      _log('reject', error);
      throw DonationFailure(_code(error, 'donation_review_failed'));
    }
  }

  /// Reads the donation inside [tx] and stops unless it is still pending, so
  /// two devices cannot both decide it.
  Future<Map<String, dynamic>> _pending(
    Transaction tx,
    DocumentReference<Map<String, dynamic>> ref,
  ) async {
    final data = (await tx.get(ref)).data();
    if (data == null) throw const DonationFailure('donation_not_found');
    if (data['status'] != DonationStatus.pendingReview.backendValue) {
      throw const DonationFailure('already_reviewed');
    }
    return data;
  }

  Query<Map<String, dynamic>> _orgQuery(String orgId) =>
      _firestore.collection(_donations).where('orgId', isEqualTo: orgId);

  String _uid() {
    final user = _auth.currentUser;
    if (user == null) throw const DonationFailure('not_signed_in');
    return user.uid;
  }

  Future<String> _orgId() async {
    final user = _auth.currentUser;
    if (user == null) throw const DonationFailure('not_signed_in');
    try {
      return await _orgResolver.ownerOrgIdOf(user);
    } on CaseFailure catch (failure) {
      throw DonationFailure(failure.code);
    }
  }

  static String _code(FirebaseException error, String fallback) =>
      error.code == 'permission-denied' ? 'permission_denied' : fallback;

  static void _log(String operation, FirebaseException error) {
    // A missing index shows here with the link that creates it.
    if (kDebugMode) {
      debugPrint('$operation failed: ${error.code} ${error.message}');
    }
  }
}
