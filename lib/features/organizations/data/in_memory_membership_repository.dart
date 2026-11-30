import 'dart:async';

import '../../access/domain/entities/permissions.dart';
import '../domain/entities/org_membership.dart';
import '../domain/repositories/membership_repository.dart';

/// Deterministic demo data for the Phase 1 slice.
class InMemoryMembershipRepository implements MembershipRepository {
  final List<OrgMembership> _memberships = [
    OrgMembership(
      id: 'm-1',
      uid: 'u-org-admin',
      orgId: 'o-1',
      role: OrgRole.orgAdmin,
      scopes: {
        AppScope.registryViewer,
        AppScope.registryWriter,
        AppScope.identitySearch,
        AppScope.aidWriter,
        AppScope.needsManager,
        AppScope.editRequester,
        AppScope.approvalDecider,
        AppScope.reportsViewer,
      },
      active: true,
    ),
    OrgMembership(
      id: 'm-2',
      uid: 'u-staff',
      orgId: 'o-1',
      role: OrgRole.orgStaff,
      scopes: {
        AppScope.registryViewer,
        AppScope.identitySearch,
        AppScope.aidWriter,
      },
      active: true,
    ),
    OrgMembership(
      id: 'm-3',
      uid: 'u-researcher',
      orgId: 'o-1',
      role: OrgRole.fieldResearcher,
      scopes: {AppScope.identitySearch},
      active: true,
    ),
  ];

  final _controllers = <String, StreamController<List<OrgMembership>>>{};

  @override
  Stream<List<OrgMembership>> watchMemberships(String orgId) {
    final controller = _controllers.putIfAbsent(
      orgId,
      () => StreamController<List<OrgMembership>>.broadcast(
        onListen: () => _emit(orgId),
      ),
    );
    return controller.stream;
  }

  @override
  Future<List<OrgMembership>> membershipsFor(String uid) async =>
      _memberships.where((m) => m.uid == uid && m.active).toList();

  @override
  Future<void> assign({
    required String uid,
    required String orgId,
    required OrgRole role,
    required Set<AppScope> scopes,
  }) async {
    _memberships.add(
      OrgMembership(
        id: 'm-${_memberships.length + 1}',
        uid: uid,
        orgId: orgId,
        role: role,
        scopes: scopes,
        active: true,
      ),
    );
    _emit(orgId);
  }

  @override
  Future<void> revoke(String membershipId) async {
    final index = _memberships.indexWhere((m) => m.id == membershipId);
    if (index < 0) return;
    final orgId = _memberships[index].orgId;
    _memberships[index] = _memberships[index].copyWith(active: false);
    _emit(orgId);
  }

  void _emit(String orgId) {
    final controller = _controllers[orgId];
    if (controller == null || !controller.hasListener) return;
    controller.add(
      List.unmodifiable(_memberships.where((m) => m.orgId == orgId)),
    );
  }

  void dispose() {
    for (final controller in _controllers.values) {
      controller.close();
    }
  }
}
