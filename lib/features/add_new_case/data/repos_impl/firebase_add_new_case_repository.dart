import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/add_new_case/data/case_validators.dart';
import 'package:wasl/features/add_new_case/data/models/case_draft.dart';
import 'package:wasl/features/add_new_case/data/models/case_enums.dart';
import 'package:wasl/features/add_new_case/data/repos/add_new_case_repository.dart';

/// Firestore-backed case creation.
///
/// The current build has no Cloud Functions, so the rules allow a signed-in
/// client to create a `households` document. A counter document allocates the
/// sequential case code inside the same transaction as the case write.
class FirebaseAddNewCaseRepository implements AddNewCaseRepository {
  const FirebaseAddNewCaseRepository(this._auth, this._firestore);

  static const String _households = 'households';
  static const String _counterDocument = 'caseCounters/global';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<List<CaseDuplicate>> findDuplicates(String nationalId) async {
    final digits = digitsOnly(nationalId);
    if (digits.length != 14) return const <CaseDuplicate>[];

    try {
      final snapshot = await _firestore
          .collection(_households)
          .where('nationalId', isEqualTo: digits)
          .limit(5)
          .get();

      return snapshot.docs
          .map(
            (doc) => CaseDuplicate.fromMap(id: doc.id, data: doc.data()),
          )
          .toList(growable: false);
    } on FirebaseException {
      throw const CaseFailure('case_lookup_failed');
    } catch (_) {
      throw const CaseFailure('case_lookup_failed');
    }
  }

  @override
  Future<CreatedCase> createCase(CaseDraft draft) async {
    final user = _auth.currentUser;
    if (user == null) throw const CaseFailure('not_signed_in');

    final caseRef = _firestore.collection(_households).doc();
    final counterRef = _firestore.doc(_counterDocument);

    try {
      final caseCode = await _firestore.runTransaction<String>((transaction) async {
        final counter = await transaction.get(counterRef);
        final current = (counter.data()?['value'] as num?)?.toInt() ?? 0;
        final next = current + 1;
        final code = 'CASE-${next.toString().padLeft(5, '0')}';

        transaction.set(
          counterRef,
          <String, dynamic>{
            'value': next,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        transaction.set(
          caseRef,
          draft.toDocument(
            caseCode: code,
            createdByUid: user.uid,
            createdAt: FieldValue.serverTimestamp(),
          ),
        );

        return code;
      });

      return CreatedCase(
        id: caseRef.id,
        caseCode: caseCode,
        status: CaseStatus.newCase,
        createdAt: DateTime.now(),
      );
    } on FirebaseException catch (error) {
      throw CaseFailure(
        error.code == 'permission-denied' ? 'permission_denied' : 'case_write_failed',
      );
    } catch (_) {
      throw const CaseFailure('case_write_failed');
    }
  }
}
