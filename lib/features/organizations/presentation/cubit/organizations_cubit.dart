import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../access/domain/entities/permissions.dart';
import '../../../access/domain/services/permission_resolver.dart';
import '../../../audit/domain/entities/audit_event.dart';
import '../../../audit/domain/repositories/audit_repository.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/org_membership.dart';
import '../../domain/entities/organization.dart';
import '../../domain/repositories/membership_repository.dart';
import '../../domain/repositories/organization_repository.dart';
import 'organizations_state.dart';

class OrganizationsCubit extends Cubit<OrganizationsState> {
  OrganizationsCubit({
    required this._organizations,
    required this._memberships,
    required this._audit,
    required AuthRepository auth,
    PermissionResolver? resolver,
  })  : _resolver = resolver ?? const PermissionResolver(),
        super(const OrganizationsState()) {
    _userSubscription = auth.watchAuthState().listen((user) {
      _user = user;
      _emitReady();
    });
    _orgSubscription = _organizations.watchOrganizations().listen((items) {
      _orgs = items;
      _emitReady();
    });
  }

  final OrganizationRepository _organizations;
  final MembershipRepository _memberships;
  final AuditRepository _audit;
  final PermissionResolver _resolver;
  StreamSubscription<AppUser?>? _userSubscription;
  StreamSubscription<List<Organization>>? _orgSubscription;
  StreamSubscription<List<OrgMembership>>? _memberSubscription;
  StreamSubscription<List<AuditEvent>>? _auditSubscription;

  AppUser? _user;
  List<Organization> _orgs = [];
  List<OrgMembership> _members = [];
  List<AuditEvent> _auditEvents = [];

  void watchWorkspace(String orgId) {
    _memberSubscription?.cancel();
    _auditSubscription?.cancel();
    _memberSubscription = _memberships.watchMemberships(orgId).listen((items) {
      _members = items;
      _emitReady();
    });
    _auditSubscription = _audit.watchRecent(limit: 20).listen((items) {
      _auditEvents = items;
      _emitReady();
    });
  }

  Future<void> approve(String orgId) async {
    if (!_can(Permission.approveOrganization)) {
      emit(state.copyWith(error: 'no_permission', clearMessage: true));
      return;
    }
    emit(state.copyWith(status: OrganizationsStatus.loading, clearError: true));
    try {
      await _organizations.approve(orgId: orgId, approvedBy: _user!.uid);
      await _record(event: 'ORG_APPROVED', targetType: 'organization', targetId: orgId);
      emit(state.copyWith(
        status: OrganizationsStatus.ready,
        message: 'org_approved',
      ));
    } catch (_) {
      emit(state.copyWith(
        status: OrganizationsStatus.error,
        error: 'backend_error',
      ));
    }
  }

  Future<void> assignStaff({
    required String uid,
    required String orgId,
    required OrgRole role,
    required Set<AppScope> scopes,
  }) async {
    if (!_can(Permission.manageOrgStaff)) {
      emit(state.copyWith(error: 'no_permission', clearMessage: true));
      return;
    }
    try {
      await _memberships.assign(uid: uid, orgId: orgId, role: role, scopes: scopes);
      await _record(
        event: 'MEMBERSHIP_CHANGED',
        targetType: 'membership',
        targetId: '$orgId:$uid',
      );
      emit(state.copyWith(message: 'membership_changed', clearError: true));
    } catch (_) {
      emit(state.copyWith(status: OrganizationsStatus.error, error: 'backend_error'));
    }
  }

  Future<void> revokeMembership(String membershipId) async {
    if (!_can(Permission.manageOrgStaff)) {
      emit(state.copyWith(error: 'no_permission', clearMessage: true));
      return;
    }
    final matches = _members.where((m) => m.id == membershipId).toList();
    final membership = matches.isEmpty ? null : matches.first;
    try {
      await _memberships.revoke(membershipId);
      await _record(
        event: 'MEMBERSHIP_CHANGED',
        targetType: 'membership',
        targetId: membership == null ? membershipId : '${membership.orgId}:${membership.uid}',
        reason: 'revoked',
      );
      emit(state.copyWith(message: 'membership_changed', clearError: true));
    } catch (_) {
      emit(state.copyWith(status: OrganizationsStatus.error, error: 'backend_error'));
    }
  }

  bool canSeeApprovalButton() => _can(Permission.approveOrganization);

  bool canManageStaff() => _can(Permission.manageOrgStaff);

  bool _can(Permission permission) {
    final user = _user;
    if (user == null) return false;
    final orgApproved = _orgs.any(
      (org) => org.id == user.orgId && org.status == OrganizationStatus.approved,
    );
    return _resolver.can(
      globalRole: user.globalRole,
      orgRole: user.orgRole,
      scopes: user.scopes,
      organizationApproved: orgApproved,
      membershipActive: user.isActive,
      permission: permission,
      actorOrgId: user.orgId,
      ownerOrgId: user.orgId,
    );
  }

  Future<void> _record({
    required String event,
    required String targetType,
    required String targetId,
    String? reason,
  }) {
    return _audit.record(
      AuditEvent(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        event: event,
        actorUid: _user?.uid ?? 'unknown',
        actorOrgId: _user?.orgId,
        targetType: targetType,
        targetId: targetId,
        reason: reason,
        timestamp: DateTime.now(),
      ),
    );
  }

  void _emitReady() {
    emit(state.copyWith(
      status: OrganizationsStatus.ready,
      organizations: _orgs,
      memberships: _members,
      audit: _auditEvents,
      clearError: true,
    ));
  }

  @override
  Future<void> close() {
    _userSubscription?.cancel();
    _orgSubscription?.cancel();
    _memberSubscription?.cancel();
    _auditSubscription?.cancel();
    return super.close();
  }
}
