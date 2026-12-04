import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/combine_latest.dart';

/// Published cases and what they collected, as live streams: when a charity
/// confirms a donation, the donor's progress bars move at once (DONOR-4).
///
/// Stream errors are [CaseFailure]s (`public_cases_load_failed`).
abstract interface class LivePublicCases {
  /// One case with its funding; `null` while it does not exist.
  Stream<PublicCaseItem?> watchCase(String id);

  /// The cases among [ids] that exist, by id, with their funding.
  Stream<Map<String, PublicCaseItem>> watchCases(List<String> ids);

  /// Funding of [ids], by id; a case with no confirmed donation is absent.
  Stream<Map<String, CaseFunding>> watchFunding(List<String> ids);
}

/// Reads `publicCases` (public) and `caseFunding` (any signed-in user).
class FirebaseLivePublicCases implements LivePublicCases {
  const FirebaseLivePublicCases(this._firestore);

  static const String _publicCases = 'publicCases';
  static const String _caseFunding = 'caseFunding';

  /// Firestore's limit for `whereIn`.
  static const int _whereInLimit = 30;

  final FirebaseFirestore _firestore;

  @override
  Stream<PublicCaseItem?> watchCase(String id) {
    return combineLatest2(
      _firestore.collection(_publicCases).doc(id).snapshots(),
      _firestore.collection(_caseFunding).doc(id).snapshots(),
      (
        DocumentSnapshot<Map<String, dynamic>> publicDoc,
        DocumentSnapshot<Map<String, dynamic>> fundingDoc,
      ) {
        final data = publicDoc.data();
        if (data == null) return null;
        return PublicCaseItem(
          publicCase: PublicCase.fromMap(id, data),
          funding: CaseFunding.fromMap(fundingDoc.data()),
        );
      },
    ).handleError(_fail);
  }

  @override
  Stream<Map<String, PublicCaseItem>> watchCases(List<String> ids) {
    return combineLatest2(
      _byIds(_publicCases, ids),
      watchFunding(ids),
      (
        Map<String, Map<String, dynamic>> cases,
        Map<String, CaseFunding> funding,
      ) => {
        for (final entry in cases.entries)
          entry.key: PublicCaseItem(
            publicCase: PublicCase.fromMap(entry.key, entry.value),
            funding: funding[entry.key] ?? CaseFunding.none,
          ),
      },
    ).handleError(_fail);
  }

  @override
  Stream<Map<String, CaseFunding>> watchFunding(List<String> ids) {
    return _byIds(_caseFunding, ids)
        .map(
          (docs) => {
            for (final entry in docs.entries)
              entry.key: CaseFunding.fromMap(entry.value),
          },
        )
        .handleError(_fail);
  }

  /// Documents of [collection] whose id is in [ids], in chunks of 30.
  Stream<Map<String, Map<String, dynamic>>> _byIds(
    String collection,
    List<String> ids,
  ) {
    final unique = ids.toSet().toList(growable: false);
    final chunks = [
      for (var i = 0; i < unique.length; i += _whereInLimit)
        unique.sublist(i, (i + _whereInLimit).clamp(0, unique.length)),
    ];
    return combineLatestList([
      for (final chunk in chunks)
        _firestore
            .collection(collection)
            .where(FieldPath.documentId, whereIn: chunk)
            .snapshots(),
    ]).map(
      (snapshots) => {
        for (final snapshot in snapshots)
          for (final doc in snapshot.docs) doc.id: doc.data(),
      },
    );
  }

  static Never _fail(Object error) {
    if (error is CaseFailure) throw error;
    throw const CaseFailure('public_cases_load_failed');
  }
}

/// Fallback used when Firebase could not be initialized.
class UnavailableLivePublicCases implements LivePublicCases {
  const UnavailableLivePublicCases();

  @override
  Stream<PublicCaseItem?> watchCase(String id) =>
      Stream.error(const CaseFailure('firebase_unavailable'));

  @override
  Stream<Map<String, PublicCaseItem>> watchCases(List<String> ids) =>
      Stream.error(const CaseFailure('firebase_unavailable'));

  @override
  Stream<Map<String, CaseFunding>> watchFunding(List<String> ids) =>
      Stream.error(const CaseFailure('firebase_unavailable'));
}
