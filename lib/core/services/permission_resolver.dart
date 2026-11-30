import 'permissions.dart';

/// Pure authorization decision shared by every feature.
/// The UI may hide buttons, but only this resolver and the trusted backend
/// grant permission.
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
    if (globalRole == GlobalRole.donor) {
      return permission == Permission.donate;
    }

    if (globalRole == GlobalRole.superAdmin) {
      return permission != Permission.donate;
    }

    // Regular users derive authority from an active membership in an approved
    // organization.
    if (orgRole == null || !membershipActive || !organizationApproved) {
      return false;
    }
    if (permission == Permission.donate) return false;

    if (permission == Permission.approveOrganization ||
        permission == Permission.suspendOrganization ||
        permission == Permission.manageAidTypes ||
        permission == Permission.transferOwnership) {
      return false;
    }

    if (orgRole == OrgRole.orgAdmin) {
      // Audit is filtered per actor by a backend function, never granted wholesale.
      return permission != Permission.viewAudit;
    }

    if (orgRole == OrgRole.fieldResearcher) {
      // Researchers search within their org and submit drafts; no final writes.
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
      Permission.suspendOrganization => false,
      Permission.viewAudit => false,
      Permission.donate => false,
      Permission.approveOrganization ||
      Permission.manageAidTypes ||
      Permission.transferOwnership => false,
    };
  }
}
