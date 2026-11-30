import '../entities/permissions.dart';

/// Pure authorization decision. UI may hide buttons, but only this resolver
/// (and the trusted backend) grants permission.
///
/// [organizationApproved] and [membershipActive] are mandatory gates: an
/// unapproved organization or a revoked member has no operational permission.
class PermissionResolver {
  const PermissionResolver();

  bool can({
    required GlobalRole globalRole,
    required OrgRole? orgRole,
    required Set<AppScope> scopes,
    required bool organizationApproved,
    required bool membershipActive,
    required Permission permission,
    String? actorOrgId,
    String? ownerOrgId,
  }) {
    // Donors are read-only public consumers.
    if (globalRole == GlobalRole.donor) {
      return permission == Permission.donate;
    }

    // Platform administration: everything except acting as a donor.
    if (globalRole == GlobalRole.superAdmin) {
      return permission != Permission.donate;
    }

    // Regular users carry GlobalRole.none and derive authority from an active
    // membership in an approved organization.
    if (orgRole == null || !membershipActive || !organizationApproved) {
      return false;
    }
    if (permission == Permission.donate) return false;

    if (permission == Permission.approveOrganization ||
        permission == Permission.manageAidTypes ||
        permission == Permission.transferOwnership) {
      return false;
    }

    if (orgRole == OrgRole.orgAdmin) {
      // Audit is filtered per actor by a backend function, never granted wholesale.
      return permission != Permission.donate && permission != Permission.viewAudit;
    }

    if (orgRole == OrgRole.fieldResearcher) {
      // Researchers submit drafts through their own flow; no final writes and
      // no full household view outside their own drafts.
      return permission == Permission.searchIdentity;
    }

    return _staffCan(scopes, permission, actorOrgId, ownerOrgId);
  }

  bool _staffCan(
    Set<AppScope> scopes,
    Permission permission,
    String? actorOrgId,
    String? ownerOrgId,
  ) {
    return switch (permission) {
      Permission.searchIdentity => scopes.contains(AppScope.identitySearch),
      Permission.viewHouseholdFull => scopes.contains(AppScope.registryViewer),
      Permission.createHousehold => scopes.contains(AppScope.registryWriter),
      Permission.requestEdit => scopes.contains(AppScope.editRequester),
      Permission.decideEdit =>
        scopes.contains(AppScope.approvalDecider) &&
            actorOrgId != null &&
            actorOrgId == ownerOrgId,
      Permission.recordAid => scopes.contains(AppScope.aidWriter),
      Permission.manageNeeds => scopes.contains(AppScope.needsManager),
      Permission.publishCase => scopes.contains(AppScope.needsManager),
      Permission.manageUsers => false,
      Permission.manageOrgStaff => false,
      Permission.viewAudit => false,
      Permission.donate => false,
      Permission.approveOrganization ||
      Permission.manageAidTypes ||
      Permission.transferOwnership => false,
    };
  }
}
