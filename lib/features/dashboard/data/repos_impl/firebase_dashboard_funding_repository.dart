import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/features/dashboard/data/repos/dashboard_funding_repository.dart';

/// Queries `publicCases` by owner and reads their `caseFunding` docs in
/// chunks (`whereIn` takes at most 30 ids).
class FirebaseDashboardFundingRepository implements DashboardFundingRepository {
  const FirebaseDashboardFundingRepository(this._firestore);

  static const String _publicCases = 'publicCases';
  static const String _caseFunding = 'caseFunding';
  static const int _chunk = 30;

  final FirebaseFirestore _firestore;

  @override
  Future<List<PublicCaseItem>> openPublicCases(String orgId) async {
    if (orgId.isEmpty) return const [];
    try {
      final published = await _firestore
          .collection(_publicCases)
          .where('ownerOrgId', isEqualTo: orgId)
          .where(
            'status',
            whereIn: [
              PublicCaseStatus.published.backendValue,
              PublicCaseStatus.paused.backendValue,
            ],
          )
          .get();
      final cases = [
        for (final doc in published.docs)
          PublicCase.fromMap(doc.id, doc.data()),
      ];
      if (cases.isEmpty) return const [];

      final funding = <String, CaseFunding>{};
      final ids = [for (final c in cases) c.id];
      final chunks = [
        for (var i = 0; i < ids.length; i += _chunk)
          ids.sublist(i, i + _chunk > ids.length ? ids.length : i + _chunk),
      ];
      final snapshots = await Future.wait([
        for (final chunk in chunks)
          _firestore
              .collection(_caseFunding)
              .where(FieldPath.documentId, whereIn: chunk)
              .get(),
      ]);
      for (final snapshot in snapshots) {
        for (final doc in snapshot.docs) {
          funding[doc.id] = CaseFunding.fromMap(doc.data());
        }
      }
      return [
        for (final c in cases)
          PublicCaseItem(
            publicCase: c,
            funding: funding[c.id] ?? CaseFunding.none,
          ),
      ];
    } on FirebaseException catch (error) {
      if (kDebugMode) debugPrint('dashboard.funding: ${error.code}');
      return const [];
    }
  }
}
