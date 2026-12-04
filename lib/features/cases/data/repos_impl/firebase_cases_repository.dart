import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/services/case_org_resolver.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/firestore/server_first_query.dart';
import 'package:wasl/features/cases/data/models/cases_page.dart';
import 'package:wasl/features/cases/data/repos/cases_repository.dart';

/// Firestore-backed cases list.
///
/// The rules let a member read only their own organization's `households`,
/// and a query must match the rules, so it always filters on `ownerOrgId`.
/// Ordering by `createdAt` needs the composite index in
/// `firestore.indexes.json` (ownerOrgId ASC, createdAt DESC).
class FirebaseCasesRepository implements CasesRepository {
  const FirebaseCasesRepository(this._auth, this._firestore, this._orgResolver);

  static const String _households = 'households';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CaseOrgResolver _orgResolver;

  @override
  Future<CasesPage> organizationCases({Object? after, int limit = 20}) async {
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
      return CasesPage(
        items: [
          for (final doc in docs) HouseholdCase.fromMap(doc.id, doc.data()),
        ],
        cursor: docs.isEmpty ? after : docs.last,
        hasMore: docs.length == limit,
      );
    } on FirebaseException catch (error) {
      if (kDebugMode) {
        // A missing index shows here with the link that creates it.
        debugPrint('organizationCases failed: ${error.code} ${error.message}');
      }
      throw CaseFailure(
        error.code == 'permission-denied'
            ? 'permission_denied'
            : 'cases_load_failed',
      );
    }
  }
}
