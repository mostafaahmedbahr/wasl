import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/services/case_org_resolver.dart';
import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/edit_requests/data/repos/edit_requests_repository.dart';
import 'package:wasl/core/error/failure.dart';

/// `editRequests` written from the app (docs v1.8). The rules check who
/// sends (an approved charity, not the owner), that the lookup lists the
/// household under that owner, and that each decision is one step from
/// `new`. Lists are filtered by org (or status for the admin) and sorted
/// here, so no composite index is needed.
class FirebaseEditRequestsRepository implements EditRequestsRepository {
  const FirebaseEditRequestsRepository(
    this._auth,
    this._firestore,
    this._orgResolver,
  );

  static const String _collection = 'editRequests';
  static const int _limit = 200;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CaseOrgResolver _orgResolver;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection(_collection);

  User _user() {
    final user = _auth.currentUser;
    if (user == null) throw const EditRequestFailure('not_signed_in');
    return user;
  }

  Future<String> _orgId(User user) async {
    try {
      return await _orgResolver.ownerOrgIdOf(user);
    } on CaseFailure catch (failure) {
      throw EditRequestFailure(failure.code);
    }
  }

  @override
  Future<void> submit(EditRequestDraft draft) async {
    final user = _user();
    final orgId = await _orgId(user);
    try {
      await _requests.add(<String, dynamic>{
        'householdId': draft.householdId,
        'caseCode': draft.caseCode,
        'nationalIdHash': draft.nationalIdHash,
        'ownerOrgId': draft.ownerOrgId,
        'requesterOrgId': orgId,
        'requesterOrgName': draft.requesterOrgName.trim(),
        'requesterUid': user.uid,
        'note': draft.note.trim(),
        'reason': draft.reason.trim(),
        'status': EditRequestStatus.newRequest.backendValue,
        'parentRequestId': draft.parentRequestId,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      if (kDebugMode) debugPrint('editRequests.submit: ${error.code}');
      throw EditRequestFailure(
        error.code == 'permission-denied'
            ? 'permission_denied'
            : 'edit_request_send_failed',
      );
    }
  }

  @override
  Future<List<EditRequest>> incoming() async {
    final orgId = await _orgId(_user());
    return _list(_requests.where('ownerOrgId', isEqualTo: orgId));
  }

  @override
  Future<List<EditRequest>> sent() async {
    final orgId = await _orgId(_user());
    return _list(_requests.where('requesterOrgId', isEqualTo: orgId));
  }

  @override
  Future<List<EditRequest>> overdue() async {
    _user();
    final now = DateTime.now();
    final pending = await _list(
      _requests.where(
        'status',
        isEqualTo: EditRequestStatus.newRequest.backendValue,
      ),
    );
    return pending.where((r) => r.isOverdue(now)).toList().reversed.toList();
  }

  Future<List<EditRequest>> _list(Query<Map<String, dynamic>> query) async {
    try {
      final snapshot = await query.limit(_limit).get();
      final items = [
        for (final doc in snapshot.docs)
          EditRequest.fromMap(doc.id, doc.data()),
      ];
      final epoch = DateTime.fromMillisecondsSinceEpoch(0);
      items.sort(
        (a, b) => (b.createdAt ?? epoch).compareTo(a.createdAt ?? epoch),
      );
      return items;
    } on FirebaseException catch (error) {
      throw EditRequestFailure(
        error.code == 'permission-denied'
            ? 'permission_denied'
            : 'edit_request_load_failed',
      );
    }
  }

  @override
  Future<EditRequest> decide(
    EditRequest request,
    EditRequestStatus status, {
    String note = '',
    bool asAdmin = false,
  }) async {
    final user = _user();
    final ref = _requests.doc(request.id);
    try {
      await _firestore.runTransaction<void>((transaction) async {
        final current = await transaction.get(ref);
        if (EditRequestStatus.fromBackend(current.data()?['status']) !=
            EditRequestStatus.newRequest) {
          throw const EditRequestFailure('already_decided');
        }
        transaction.update(ref, <String, dynamic>{
          'status': status.backendValue,
          'decisionNote': note.trim(),
          'decidedByUid': user.uid,
          'decidedByAdmin': asAdmin,
          'decidedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
      return request.decided(
        status,
        note: note.trim(),
        byAdmin: asAdmin,
        at: DateTime.now(),
      );
    } on EditRequestFailure {
      rethrow;
    } on FirebaseException catch (error) {
      if (kDebugMode) debugPrint('editRequests.decide: ${error.code}');
      throw EditRequestFailure(
        error.code == 'permission-denied'
            ? 'permission_denied'
            : 'edit_request_decide_failed',
      );
    }
  }
}
