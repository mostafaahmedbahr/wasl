import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/cases/data/services/case_change_notifier.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/date_parsing.dart';
import 'package:wasl/features/case_details/data/models/case_donations_summary.dart';
import 'package:wasl/features/case_details/data/repos/case_details_repository.dart';

/// Reads `households/{id}` and moves its status. The rules allow reading only
/// for the owning charity (or its staff) and the app admin, and writing the
/// status only for the owner, one state-machine step at a time.
class FirebaseCaseDetailsRepository implements CaseDetailsRepository {
  const FirebaseCaseDetailsRepository(
    this._auth,
    this._firestore, [
    this._changes,
  ]);

  static const String _households = 'households';
  static const String _publicCases = 'publicCases';
  static const String _caseFunding = 'caseFunding';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CaseChangeNotifier? _changes;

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

  @override
  Future<CaseDonationsSummary> donationsSummary(String caseId) async {
    try {
      final results = await Future.wait([
        _firestore.collection(_publicCases).doc(caseId).get(),
        _firestore.collection(_caseFunding).doc(caseId).get(),
      ]);
      final publicData = results[0].data();
      return CaseDonationsSummary(
        publicCase: publicData == null
            ? null
            : PublicCase.fromMap(caseId, publicData),
        funding: CaseFunding.fromMap(results[1].data()),
      );
    } on FirebaseException {
      return CaseDonationsSummary.none;
    }
  }

  @override
  Future<HouseholdCase> changeStatus(
    HouseholdCase item,
    CaseStatus next, {
    String? reason,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw const CaseFailure('not_signed_in');
    if (!item.status.canTransitionTo(next)) {
      throw const CaseFailure('status_not_allowed');
    }
    final note = reason?.trim() ?? '';
    final caseRef = _firestore.collection(_households).doc(item.id);
    final publicRef = _firestore.collection(_publicCases).doc(item.id);

    try {
      await _firestore.runTransaction<void>((transaction) async {
        final snapshot = await transaction.get(caseRef);
        final data = snapshot.data();
        if (data == null) throw const CaseFailure('case_not_found');
        final version = parseInt(data['version']) ?? 1;
        if (version != item.version ||
            data['status'] != item.status.backendValue) {
          throw const CaseFailure('case_changed');
        }
        // Reads must come before writes in a transaction.
        final publicCase = next.isClosed
            ? await transaction.get(publicRef)
            : null;

        final history = <Object?>[
          ...(data['statusHistory'] as List<Object?>? ?? const <Object?>[]),
          <String, dynamic>{
            'from': item.status.backendValue,
            'to': next.backendValue,
            'byUid': user.uid,
            'byName': user.displayName ?? '',
            // Server timestamps are not allowed inside arrays; the rules
            // accept device time within ten minutes of the server's.
            'at': Timestamp.now(),
            'reason': note.isEmpty ? null : note,
          },
        ];
        transaction.update(caseRef, <String, dynamic>{
          'status': next.backendValue,
          'statusHistory': history,
          'updatedAt': FieldValue.serverTimestamp(),
          'updatedByUid': user.uid,
          'version': version + 1,
        });
        final publicStatus = publicCase?.data()?['status'];
        if (publicCase != null &&
            publicCase.exists &&
            publicStatus != PublicCaseStatus.closed.backendValue) {
          transaction.update(publicRef, <String, dynamic>{
            'status': PublicCaseStatus.closed.backendValue,
            // Lets donors tell "aid delivered" from rejected / archived.
            'closedReason': next.backendValue,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      });
    } on CaseFailure {
      rethrow;
    } on FirebaseException catch (error) {
      throw CaseFailure(
        error.code == 'permission-denied'
            ? 'permission_denied'
            : 'status_change_failed',
      );
    }
    _changes?.caseChanged(item.id);
    return caseById(item.id);
  }
}
