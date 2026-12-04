import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/aid_record.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/services/cloudinary_service.dart';
import 'package:wasl/features/aid_records/data/models/aid_record_draft.dart';
import 'package:wasl/features/aid_records/data/repos/aid_records_repository.dart';

/// `aidRecords/{id}`: the owning charity creates them, nobody edits or
/// deletes them. Read with two equality filters (no composite index) and
/// sorted in the app.
class FirebaseAidRecordsRepository implements AidRecordsRepository {
  const FirebaseAidRecordsRepository(
    this._auth,
    this._firestore,
    this._uploader,
  );

  static const String _aidRecords = 'aidRecords';
  static const int _limit = 200;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final ImageUploader _uploader;

  @override
  Future<List<AidRecord>> recordsFor(HouseholdCase householdCase) async {
    if (_auth.currentUser == null) throw const CaseFailure('not_signed_in');
    try {
      final snapshot = await _firestore
          .collection(_aidRecords)
          .where('orgId', isEqualTo: householdCase.ownerOrgId)
          .where('caseId', isEqualTo: householdCase.id)
          .limit(_limit)
          .get();
      return snapshot.docs
          .map((doc) => AidRecord.fromMap(doc.data(), id: doc.id))
          .toList(growable: false);
    } on FirebaseException catch (error) {
      _log('load', error);
      throw CaseFailure(
        error.code == 'permission-denied'
            ? 'permission_denied'
            : 'aid_load_failed',
      );
    }
  }

  @override
  Future<AidRecord> add(
    HouseholdCase householdCase,
    AidRecordDraft draft,
  ) async {
    final user = _auth.currentUser;
    if (user == null) throw const CaseFailure('not_signed_in');

    CloudinaryUpload? upload;
    if (draft.proof != null) {
      try {
        upload = await _uploader.uploadImage(draft.proof!);
      } on ImageUploadFailure catch (failure) {
        throw CaseFailure(failure.code);
      }
    }

    final notes = draft.notes.trim();
    final record = AidRecord(
      caseId: householdCase.id,
      orgId: householdCase.ownerOrgId,
      type: draft.type,
      value: draft.value,
      quantity: draft.quantity,
      date: draft.date,
      deliveredByUid: user.uid,
      deliveredByName: user.displayName ?? '',
      deliveryMethod: draft.deliveryMethod,
      proofUrl: upload?.url,
      proofPublicId: upload?.publicId,
      notes: notes.isEmpty ? null : notes,
      supersedes: draft.supersedes?.id,
    );
    final ref = _firestore.collection(_aidRecords).doc();
    try {
      await ref.set(<String, dynamic>{
        ...record.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      _log('add', error);
      throw CaseFailure(
        error.code == 'permission-denied'
            ? 'permission_denied'
            : 'aid_save_failed',
      );
    }
    return AidRecord.fromMap(<String, dynamic>{
      ...record.toMap(),
      'createdAt': DateTime.now(),
    }, id: ref.id);
  }

  void _log(String step, FirebaseException error) {
    if (kDebugMode) {
      debugPrint('aidRecords $step: ${error.code} ${error.message}');
    }
  }
}
