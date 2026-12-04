import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/repos/org_cases_repository.dart';
import 'package:wasl/core/cases/data/services/case_org_resolver.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/firestore/server_first_query.dart';

/// Pages `households` with the `(ownerOrgId, createdAt desc)` index; the
/// rules only allow a member to read its own organization's cases.
class FirebaseOrgCasesRepository implements OrgCasesRepository {
  const FirebaseOrgCasesRepository(
    this._auth,
    this._firestore,
    this._orgResolver,
  );

  static const String _households = 'households';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CaseOrgResolver _orgResolver;

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  Future<OrgCasesPage> page({Object? after, required int limit}) async {
    final user = _auth.currentUser;
    if (user == null) throw const CaseFailure('not_signed_in');
    final ownerOrgId = await _orgResolver.ownerOrgIdOf(user);

    try {
      var query = _firestore
          .collection(_households)
          .where('ownerOrgId', isEqualTo: ownerOrgId)
          .orderBy('createdAt', descending: true)
          .limit(limit);
      if (after is DocumentSnapshot) query = query.startAfterDocument(after);
      final snapshot = await query.getServerFirst();
      final docs = snapshot.docs;
      return OrgCasesPage(
        items: [
          for (final doc in docs) HouseholdCase.fromMap(doc.id, doc.data()),
        ],
        cursor: docs.isEmpty ? after : docs.last,
        hasMore: docs.length == limit,
      );
    } on FirebaseException catch (error) {
      _log('page', error);
      throw CaseFailure(_code(error));
    }
  }

  @override
  Future<HouseholdCase?> byId(String id) async {
    try {
      final doc = await _firestore.collection(_households).doc(id).get();
      final data = doc.data();
      return data == null ? null : HouseholdCase.fromMap(doc.id, data);
    } on FirebaseException catch (error) {
      // A case moved to another org is no longer readable: treat as gone.
      if (error.code == 'permission-denied') return null;
      _log('byId', error);
      throw CaseFailure(_code(error));
    }
  }

  static String _code(FirebaseException error) =>
      error.code == 'permission-denied'
      ? 'permission_denied'
      : 'cases_load_failed';

  static void _log(String operation, FirebaseException error) {
    if (kDebugMode) {
      debugPrint('orgCases.$operation: ${error.code} ${error.message}');
    }
  }
}
