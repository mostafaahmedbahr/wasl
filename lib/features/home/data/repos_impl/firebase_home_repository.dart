import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/core/cases/data/services/live_public_cases.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/home/data/repos/home_repository.dart';

/// The donor's own `donations` (the rules allow `donorUid == uid`) plus
/// [LivePublicCases] for the cases they went to.
class FirebaseHomeRepository implements HomeRepository {
  const FirebaseHomeRepository(this._auth, this._firestore, this._cases);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final LivePublicCases _cases;

  @override
  Stream<List<Donation>> watchMyDonations({int limit = 100}) {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.error(const DonationFailure('not_signed_in'));
    }
    return _firestore
        .collection('donations')
        .where('donorUid', isEqualTo: user.uid)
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
            throw const DonationFailure('donations_load_failed');
          }
          throw error;
        });
  }

  @override
  Stream<Map<String, PublicCaseItem>> watchCases(List<String> ids) =>
      _cases.watchCases(ids);
}
