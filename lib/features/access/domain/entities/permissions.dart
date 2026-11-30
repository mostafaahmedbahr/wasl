// Access vocabulary shared by authentication, organizations and later features.
// Values mirror docs/03-access-control.md exactly.

enum GlobalRole { superAdmin, donor, none }

enum OrgRole { orgAdmin, orgStaff, fieldResearcher }

enum AppScope {
  registryViewer,
  registryWriter,
  identitySearch,
  aidWriter,
  needsManager,
  editRequester,
  approvalDecider,
  reportsViewer,
}

enum Permission {
  approveOrganization,
  manageUsers,
  manageAidTypes,
  createHousehold,
  viewHouseholdFull,
  searchIdentity,
  requestEdit,
  decideEdit,
  recordAid,
  manageNeeds,
  publishCase,
  donate,
  viewAudit,
  manageOrgStaff,
  transferOwnership,
}

extension GlobalRoleX on GlobalRole {
  static GlobalRole fromBackend(String? value) => switch (value) {
        'SUPER_ADMIN' => GlobalRole.superAdmin,
        'DONOR' => GlobalRole.donor,
        _ => GlobalRole.none,
      };

  String get backendValue => switch (this) {
        GlobalRole.superAdmin => 'SUPER_ADMIN',
        GlobalRole.donor => 'DONOR',
        GlobalRole.none => 'NONE',
      };
}

extension OrgRoleX on OrgRole {
  static OrgRole fromBackend(String? value) => switch (value) {
        'ORG_ADMIN' => OrgRole.orgAdmin,
        'ORG_STAFF' => OrgRole.orgStaff,
        'FIELD_RESEARCHER' => OrgRole.fieldResearcher,
        _ => OrgRole.orgStaff,
      };

  String get backendValue => switch (this) {
        OrgRole.orgAdmin => 'ORG_ADMIN',
        OrgRole.orgStaff => 'ORG_STAFF',
        OrgRole.fieldResearcher => 'FIELD_RESEARCHER',
      };
}

extension AppScopeX on AppScope {
  static AppScope? fromBackend(String? value) => switch (value) {
        'registry_viewer' => AppScope.registryViewer,
        'registry_writer' => AppScope.registryWriter,
        'identity_search' => AppScope.identitySearch,
        'aid_writer' => AppScope.aidWriter,
        'needs_manager' => AppScope.needsManager,
        'edit_requester' => AppScope.editRequester,
        'approval_decider' => AppScope.approvalDecider,
        'reports_viewer' => AppScope.reportsViewer,
        _ => null,
      };

  String get backendValue => switch (this) {
        AppScope.registryViewer => 'registry_viewer',
        AppScope.registryWriter => 'registry_writer',
        AppScope.identitySearch => 'identity_search',
        AppScope.aidWriter => 'aid_writer',
        AppScope.needsManager => 'needs_manager',
        AppScope.editRequester => 'edit_requester',
        AppScope.approvalDecider => 'approval_decider',
        AppScope.reportsViewer => 'reports_viewer',
      };
}
