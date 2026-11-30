import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/backend/backend_actions.dart';
import '../../access/domain/entities/permissions.dart';
import '../domain/entities/org_membership.dart';
import '../domain/repositories/membership_repository.dart';

/// Reads Firestore directly; writes go through [BackendActions] (Cloud Functions).
class FirebaseMembershipRepository implements MembershipRepository {
  const FirebaseMembershipRepository(this._db, this._actions);

  final FirebaseFirestore _db;
  final BackendActions _actions;

  @override
  Stream<List<OrgMembership>> watchMemberships(String orgId) {
    return _db
        .collection('orgMemberships')
        .where('orgId', isEqualTo: orgId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_map).toList());
  }

  @override
  Future<List<OrgMembership>> membershipsFor(String uid) async {
    final snapshot = await _db
        .collection('orgMemberships')
        .where('uid', isEqualTo: uid)
        .where('status', isEqualTo: 'active')
        .get();
    return snapshot.docs.map(_map).toList();
  }

  @override
  Future<void> assign({
    required String uid,
    required String orgId,
    required OrgRole role,
    required Set<AppScope> scopes,
  }) =>
      _actions.assignStaff(
        uid: uid,
        orgId: orgId,
        role: role,
        scopes: scopes,
      );

  @override
  Future<void> revoke(String membershipId) async {
    // The server re-reads the membership and re-checks org authority; the
    // client only supplies the immutable id.
    await _actions.revokeMembership(membershipId: membershipId);
  }

  OrgMembership _map(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final scopes = (data['scopes'] as List<dynamic>? ?? const [])
        .map((value) => AppScopeX.fromBackend(value as String?))
        .whereType<AppScope>()
        .toSet();
    return OrgMembership(
      id: doc.id,
      uid: data['uid'] as String? ?? '',
      orgId: data['orgId'] as String? ?? '',
      role: OrgRoleX.fromBackend(data['role'] as String?),
      scopes: scopes,
      active: data['status'] == 'active',
    );
  }
}
