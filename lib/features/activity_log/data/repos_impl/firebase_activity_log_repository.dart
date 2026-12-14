import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wasl/core/auth/data/models/org_membership.dart';
import 'package:wasl/core/cases/data/models/aid_record.dart';
import 'package:wasl/core/cases/data/services/case_org_resolver.dart';
import 'package:wasl/core/cases/data/services/org_cases_store.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/activity_log/data/models/activity_entry.dart';
import 'package:wasl/features/activity_log/data/repos/activity_log_repository.dart';

/// Reads the sources of the log in parallel. Every query filters on the
/// charity's id (what the read rules check) and uses an existing index.
class FirebaseActivityLogRepository implements ActivityLogRepository {
  const FirebaseActivityLogRepository(
    this._auth,
    this._firestore,
    this._orgResolver,
    this._cases,
  );

  static const int _perSource = 100;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CaseOrgResolver _orgResolver;
  final OrgCasesStore _cases;

  @override
  Future<List<ActivityEntry>> recent({required String unknownActor}) async {
    final user = _auth.currentUser;
    if (user == null) throw const StaffFailure('not_signed_in');
    final String orgId;
    try {
      orgId = await _orgResolver.ownerOrgIdOf(user);
    } on CaseFailure catch (failure) {
      throw StaffFailure(failure.code);
    }

    try {
      final results = await Future.wait<Object>([
        _cases.ensureLoaded(),
        _donations(orgId, DonationStatus.confirmed),
        _donations(orgId, DonationStatus.rejected),
        _query('aidRecords', 'orgId', orgId),
        _query('publicCases', 'ownerOrgId', orgId),
        _query(OrgMembership.collection, 'orgId', orgId),
        _query('editRequests', 'ownerOrgId', orgId),
        _firestore.collection('users').doc(orgId).get(),
      ]);
      final snapshot = results[0] as OrgCasesSnapshot;
      final org = (results[7] as DocumentSnapshot<Map<String, dynamic>>).data();
      final profile = org?['organizationProfile'];

      return ActivityLog.build(
        orgId: orgId,
        orgName: _orgName(profile, org),
        cases: snapshot.cases,
        donations: [
          ...results[1] as List<Donation>,
          ...results[2] as List<Donation>,
        ],
        aidRecords: [
          for (final doc in _docs(results[3]))
            AidRecord.fromMap(doc.data(), id: doc.id),
        ],
        published: [
          for (final doc in _docs(results[4]))
            if (_uid(doc.data()['publishedByUid']) case final by?)
              if (_time(doc.data()['publishedAt']) case final at?)
                (caseId: doc.id, byUid: by, at: at),
        ],
        members: [
          for (final doc in _docs(results[5]))
            ?OrgMembership.fromMap(doc.id, doc.data()),
        ],
        decisions: [
          for (final doc in _docs(results[6]))
            if (_decision(doc.id, doc.data()) case final event?) event,
        ],
        unknownActor: unknownActor,
      );
    } on FirebaseException catch (error) {
      throw StaffFailure(
        error.code == 'permission-denied'
            ? 'permission_denied'
            : 'activity_load_failed',
      );
    }
  }

  /// Newest reviewed first by creation (the `(orgId, status, createdAt)`
  /// index); sorted by review time when the log is built.
  Future<List<Donation>> _donations(String orgId, DonationStatus status) async {
    final snapshot = await _firestore
        .collection('donations')
        .where('orgId', isEqualTo: orgId)
        .where('status', isEqualTo: status.backendValue)
        .orderBy('createdAt', descending: true)
        .limit(_perSource)
        .get();
    return [
      for (final doc in snapshot.docs) Donation.fromMap(doc.id, doc.data()),
    ];
  }

  Future<QuerySnapshot<Map<String, dynamic>>> _query(
    String collection,
    String field,
    String orgId,
  ) => _firestore.collection(collection).where(field, isEqualTo: orgId).get();

  static List<QueryDocumentSnapshot<Map<String, dynamic>>> _docs(
    Object result,
  ) => (result as QuerySnapshot<Map<String, dynamic>>).docs;

  static DecisionEvent? _decision(String id, Map<String, dynamic> data) {
    final request = EditRequest.fromMap(id, data);
    final by = _uid(data['decidedByUid']);
    final at = request.decidedAt;
    if (request.isPending || by == null || at == null) return null;
    return (
      caseCode: request.caseCode,
      byUid: by,
      at: at,
      status: request.status,
      note: request.decisionNote,
    );
  }

  static String _orgName(Object? profile, Map<String, dynamic>? org) {
    for (final value in [
      if (profile is Map) profile['nameAr'],
      if (profile is Map) profile['nameEn'],
      org?['displayName'],
    ]) {
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return '';
  }

  static String? _uid(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  static DateTime? _time(Object? value) =>
      value is Timestamp ? value.toDate() : null;
}
