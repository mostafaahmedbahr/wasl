import 'dart:async';

import '../../../../core/services/permissions.dart';
import '../models/org_membership.dart';
import '../repos/membership_repository.dart';

class InMemoryMembershipRepository implements MembershipRepository {
  final List<OrgMembership> _memberships = [
    OrgMembership(
      id: 'm-1',
      uid: 'demo-org',
      orgId: 'demo-org-1',
      role: OrgRole.orgAdmin,
      scopes: const {
        AppScope.registryViewer,
        AppScope.registryWriter,
        AppScope.identitySearch,
        AppScope.aidWriter,
        AppScope.needsManager,
        AppScope.editRequester,
        AppScope.approvalDecider,
        AppScope.reportsViewer,
      },
    ),
    OrgMembership(
      id: 'm-2',
      uid: 'demo-staff',
      orgId: 'demo-org-1',
      role: OrgRole.orgStaff,
      scopes: const {
        AppScope.registryViewer,
        AppScope.identitySearch,
        AppScope.aidWriter,
      },
    ),
    OrgMembership(
      id: 'm-3',
      uid: 'demo-researcher',
      orgId: 'demo-org-1',
      role: OrgRole.fieldResearcher,
      scopes: const {AppScope.identitySearch},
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
      ),
    );
    _emit(orgId);
  }

  @override
  Future<void> revoke(String membershipId) async {
    final index = _memberships.indexWhere((item) => item.id == membershipId);
    if (index < 0) return;
    final orgId = _memberships[index].orgId;
    _memberships[index] = _memberships[index].copyWith(active: false);
    _emit(orgId);
  }

  void _emit(String orgId) {
    final controller = _controllers[orgId];
    if (controller == null || !controller.hasListener) return;
    controller.add(
      List.unmodifiable(_memberships.where((item) => item.orgId == orgId)),
    );
  }

  Future<void> dispose() async {
    for (final controller in _controllers.values) {
      await controller.close();
    }
  }
}
