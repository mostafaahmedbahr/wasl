import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/services/case_org_resolver.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/firestore/server_first_query.dart';
import 'package:wasl/features/dashboard/data/repos/dashboard_repository.dart';

/// Reads up to [maxCases] of the organization's newest households using the
/// existing `(ownerOrgId, createdAt desc)` index.
class FirebaseDashboardRepository implements DashboardRepository {
  const FirebaseDashboardRepository(
    this._auth,
    this._firestore,
    this._orgResolver, {
    this.maxCases = 1000,
  });

  static const String _households = 'households';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CaseOrgResolver _orgResolver;
  final int maxCases;

  @override
  Future<DashboardSource> organizationCases() async {
    final user = _auth.currentUser;
    if (user == null) throw const CaseFailure('not_signed_in');
    final ownerOrgId = await _orgResolver.ownerOrgIdOf(user);

    try {
      final snapshot = await _firestore
          .collection(_households)
          .where('ownerOrgId', isEqualTo: ownerOrgId)
          .orderBy('createdAt', descending: true)
          .limit(maxCases)
          .getServerFirst();
      return DashboardSource(
        cases: [
          for (final doc in snapshot.docs)
            HouseholdCase.fromMap(doc.id, doc.data()),
        ],
        truncated: snapshot.docs.length == maxCases,
      );
    } on FirebaseException catch (error) {
      throw CaseFailure(
        error.code == 'permission-denied'
            ? 'permission_denied'
            : 'cases_load_failed',
      );
    }
  }
}
