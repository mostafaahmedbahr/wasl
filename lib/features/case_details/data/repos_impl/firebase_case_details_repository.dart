import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/case_details/data/repos/case_details_repository.dart';

/// Reads `households/{id}`. The rules allow it only for the owning charity
/// (or its staff) and the app admin.
class FirebaseCaseDetailsRepository implements CaseDetailsRepository {
  const FirebaseCaseDetailsRepository(this._auth, this._firestore);

  static const String _households = 'households';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<HouseholdCase> caseById(String id) async {
    if (_auth.currentUser == null) throw const CaseFailure('not_signed_in');
    try {
      final snapshot = await _firestore.collection(_households).doc(id).get();
      final data = snapshot.data();
      if (!snapshot.exists || data == null) {
        throw const CaseFailure('case_not_found');
      }
      return HouseholdCase.fromMap(snapshot.id, data);
    } on FirebaseException catch (error) {
      throw CaseFailure(
        error.code == 'permission-denied'
            ? 'permission_denied'
            : 'case_load_failed',
      );
    }
  }
}
