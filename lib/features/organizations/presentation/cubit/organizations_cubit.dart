// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/permission_resolver.dart';
import '../../../../core/services/permissions.dart';
import '../../../login/data/models/app_user.dart';
import '../../../login/data/repos/auth_repository.dart';
import '../../data/models/org_membership.dart';
import '../../data/models/organization.dart';
import '../../data/repos/membership_repository.dart';
import '../../data/repos/organization_repository.dart';
import '../states/organizations_state.dart';

class OrganizationsCubit extends Cubit<OrganizationsState> {
  OrganizationsCubit({
    required OrganizationRepository organizations,
    required MembershipRepository memberships,
    required AuthRepository auth,
    PermissionResolver? resolver,
  })  : _organizations = organizations,
        _memberships = memberships,
        _resolver = resolver ?? const PermissionResolver(),
        super(const OrganizationsState()) {
    _userSubscription = auth.authStateChanges().listen((user) {
      _user = user;
      _watchCurrentOrg();
      _emitReady();
    });
    _orgSubscription = _organizations.watchOrganizations().listen((items) {
      _orgs = items;
      _emitReady();
    });
  }

  final OrganizationRepository _organizations;
  final MembershipRepository _memberships;
  final PermissionResolver _resolver;

  StreamSubscription<AppUser?>? _userSubscription;
  StreamSubscription<List<Organization>>? _orgSubscription;
  StreamSubscription<List<OrgMembership>>? _memberSubscription;

  AppUser? _user;
  List<Organization> _orgs = const [];
  List<OrgMembership> _members = const [];
  String? _watchedOrgId;

  bool get canApprove => _can(Permission.approveOrganization);
  bool get canSuspend => _can(Permission.suspendOrganization);
  bool get canManageStaff => _can(Permission.manageOrgStaff);

  Future<void> approve(String orgId) async {
    if (!canApprove) return _deny();
    await _run(
      () => _organizations.approve(
        orgId: orgId,
        approvedBy: _user!.uid,
      ),
      message: 'org_approved',
    );
  }

  Future<void> suspend(String orgId, {required String reason}) async {
    if (!canSuspend) return _deny();
    await _run(
      () => _organizations.suspend(orgId: orgId, reason: reason),
      message: 'org_suspended',
    );
  }

  Future<void> assignStaff({
    required String uid,
    required String orgId,
    required OrgRole role,
    required Set<AppScope> scopes,
  }) async {
    if (!canManageStaff) return _deny();
    await _run(
      () => _memberships.assign(
        uid: uid,
        orgId: orgId,
        role: role,
        scopes: scopes,
      ),
      message: 'membership_changed',
    );
  }

  Future<void> revokeMembership(String membershipId) async {
    if (!canManageStaff) return _deny();
    await _run(
      () => _memberships.revoke(membershipId),
      message: 'membership_changed',
    );
  }

  Future<void> _run(
    Future<void> Function() action, {
    required String message,
  }) async {
    emit(state.copyWith(
      status: OrganizationsStatus.loading,
      clearError: true,
      clearMessage: true,
    ));
    try {
      await action();
      if (!isClosed) {
        emit(state.copyWith(
          status: OrganizationsStatus.ready,
          message: message,
        ));
      }
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(
          status: OrganizationsStatus.error,
          error: 'backend_error',
        ));
      }
    }
  }

  void _deny() {
    emit(state.copyWith(
      status: OrganizationsStatus.ready,
      error: 'no_permission',
      clearMessage: true,
    ));
  }

  void _watchCurrentOrg() {
    final orgId = _user?.orgId;
    if (orgId == null || orgId == _watchedOrgId) return;
    _watchedOrgId = orgId;
    _memberSubscription?.cancel();
    _memberSubscription = _memberships.watchMemberships(orgId).listen((items) {
      _members = items;
      _emitReady();
    });
  }

  void _emitReady() {
    if (isClosed) return;
    emit(state.copyWith(
      status: OrganizationsStatus.ready,
      organizations: _orgs,
      memberships: _members,
    ));
  }

  bool _can(Permission permission) {
    final user = _user;
    if (user == null) return false;
    final orgApproved = _orgs.any(
      (org) => org.id == user.orgId &&
          org.status == OrganizationStatus.approved,
    );
    return _resolver.can(
      globalRole: user.globalRole,
      orgRole: user.orgRole,
      scopes: user.scopes,
      organizationApproved: user.organizationApproved && orgApproved,
      membershipActive: user.membershipActive,
      permission: permission,
      actorOrgId: user.orgId,
      ownerOrgId: user.orgId,
    );
  }

  @override
  Future<void> close() async {
    await _userSubscription?.cancel();
    await _orgSubscription?.cancel();
    await _memberSubscription?.cancel();
    await super.close();
  }
}
