import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/public_cases/data/models/public_case_item.dart';
import 'package:wasl/features/public_cases/data/repos/public_cases_repository.dart';

/// Reads `publicCases` (public) and `caseFunding` (any signed-in user).
/// The list needs the `status + publishedAt` index.
class FirebasePublicCasesRepository implements PublicCasesRepository {
  const FirebasePublicCasesRepository(this._firestore);

  static const String _publicCases = 'publicCases';
  static const String _caseFunding = 'caseFunding';

  /// Firestore's limit for `whereIn`.
  static const int _whereInLimit = 30;

  final FirebaseFirestore _firestore;

  @override
  Future<PublicCasesPage> publishedCases({
    Object? after,
    int limit = 30,
  }) async {
    try {
      var query = _firestore
          .collection(_publicCases)
          .where('status', isEqualTo: PublicCaseStatus.published.backendValue)
          .orderBy('publishedAt', descending: true)
          .limit(limit);
      if (after is DocumentSnapshot) query = query.startAfterDocument(after);

      final docs = (await query.get()).docs;
      final cases = [
        for (final doc in docs) PublicCase.fromMap(doc.id, doc.data()),
      ];
      final funding = await _fundingOf([for (final c in cases) c.id]);
      return PublicCasesPage(
        items: [
          for (final c in cases)
            PublicCaseItem(
              publicCase: c,
              funding: funding[c.id] ?? CaseFunding.none,
            ),
        ],
        cursor: docs.isEmpty ? after : docs.last,
        hasMore: docs.length == limit,
      );
    } on FirebaseException catch (error) {
      _log('publishedCases', error);
      throw const CaseFailure('public_cases_load_failed');
    }
  }

  @override
  Future<PublicCaseItem> caseById(String id) async {
    try {
      final doc = await _firestore.collection(_publicCases).doc(id).get();
      final data = doc.data();
      if (data == null) throw const CaseFailure('case_not_found');
      final funding = await _firestore.collection(_caseFunding).doc(id).get();
      return PublicCaseItem(
        publicCase: PublicCase.fromMap(doc.id, data),
        funding: CaseFunding.fromMap(funding.data()),
      );
    } on FirebaseException catch (error) {
      _log('caseById', error);
      throw const CaseFailure('public_cases_load_failed');
    }
  }

  Future<Map<String, CaseFunding>> _fundingOf(List<String> ids) async {
    final result = <String, CaseFunding>{};
    for (var i = 0; i < ids.length; i += _whereInLimit) {
      final chunk = ids.sublist(i, (i + _whereInLimit).clamp(0, ids.length));
      final snapshot = await _firestore
          .collection(_caseFunding)
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      for (final doc in snapshot.docs) {
        result[doc.id] = CaseFunding.fromMap(doc.data());
      }
    }
    return result;
  }

  static void _log(String operation, FirebaseException error) {
    if (kDebugMode) {
      debugPrint('publicCases.$operation: ${error.code} ${error.message}');
    }
  }
}
