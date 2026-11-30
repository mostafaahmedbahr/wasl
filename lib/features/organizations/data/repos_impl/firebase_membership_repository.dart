import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/backend/backend_actions.dart';
import '../../../../core/services/permissions.dart';
import '../models/org_membership.dart';
import '../repos/membership_repository.dart';

/// Client reads orgMemberships; every mutation goes through a trusted callable.
class FirebaseMembershipRepository implements MembershipRepository {
  const FirebaseMembershipRepository(this._firestore, this._backend);

  final FirebaseFirestore _firestore;
  final BackendActions _backend;

  @override
  Stream<List<OrgMembership>> watchMemberships(String orgId) => _firestore
      .collection('orgMemberships')
      .where('orgId', isEqualTo: orgId)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(_map).toList());

  @override
  Future<void> assign({
    required String uid,
    required String orgId,
    required OrgRole role,
    required Set<AppScope> scopes,
  }) =>
      _backend.assignStaff(
        uid: uid,
        orgId: orgId,
        role: role,
        scopes: scopes,
      );

  @override
  Future<void> revoke(String membershipId) =>
      _backend.revokeMembership(membershipId: membershipId);

  OrgMembership _map(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final rawScopes = data['scopes'];
    final scopes = <AppScope>{};
    if (rawScopes is List) {
      for (final value in rawScopes) {
        final scope = AppScopeX.fromBackend(value is String ? value : null);
        if (scope != null) scopes.add(scope);
      }
    }
    final active = data['active'] is bool
        ? data['active'] as bool
        : data['status'] == 'active';

    return OrgMembership(
      id: doc.id,
      uid: _text(data['uid']),
      orgId: _text(data['orgId']),
      role: OrgRoleX.fromBackend(_text(data['role'])),
      scopes: scopes,
      active: active,
      assignedBy: data['assignedBy'] is String ? data['assignedBy'] as String : null,
    );
  }

  static String _text(Object? value) => value is String ? value : '';
}
