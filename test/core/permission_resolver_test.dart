import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/services/permission_resolver.dart';
import 'package:wasl/core/services/permissions.dart';

void main() {
  const resolver = PermissionResolver();

  bool decide({
    required GlobalRole globalRole,
    OrgRole? orgRole,
    Set<AppScope> scopes = const {},
    bool organizationApproved = true,
    bool membershipActive = true,
    required Permission permission,
    String actorOrgId = 'o-1',
    String ownerOrgId = 'o-1',
  }) {
    return resolver.can(
      globalRole: globalRole,
      orgRole: orgRole,
      scopes: scopes,
      organizationApproved: organizationApproved,
      membershipActive: membershipActive,
      permission: permission,
      actorOrgId: actorOrgId,
      ownerOrgId: ownerOrgId,
    );
  }

  test('donor can only donate', () {
    expect(decide(globalRole: GlobalRole.donor, permission: Permission.donate), isTrue);
    expect(
      decide(globalRole: GlobalRole.donor, permission: Permission.viewHouseholdFull),
      isFalse,
    );
  });

  test('unapproved org or revoked membership has no write power', () {
    expect(
      decide(
        globalRole: GlobalRole.none,
        orgRole: OrgRole.orgAdmin,
        organizationApproved: false,
        permission: Permission.createHousehold,
      ),
      isFalse,
    );
    expect(
      decide(
        globalRole: GlobalRole.none,
        orgRole: OrgRole.orgStaff,
        membershipActive: false,
        scopes: const {AppScope.registryWriter},
        permission: Permission.createHousehold,
      ),
      isFalse,
    );
  });

  test('cross-organization edit approval is denied', () {
    expect(
      decide(
        globalRole: GlobalRole.none,
        orgRole: OrgRole.orgStaff,
        scopes: const {AppScope.approvalDecider},
        permission: Permission.decideEdit,
        ownerOrgId: 'o-2',
      ),
      isFalse,
    );
  });

  test('researcher searches but cannot write final data', () {
    expect(
      decide(
        globalRole: GlobalRole.none,
        orgRole: OrgRole.fieldResearcher,
        permission: Permission.searchIdentity,
      ),
      isTrue,
    );
    expect(
      decide(
        globalRole: GlobalRole.none,
        orgRole: OrgRole.fieldResearcher,
        permission: Permission.createHousehold,
      ),
      isFalse,
    );
  });

  test('admin governs but cannot donate', () {
    expect(
      decide(globalRole: GlobalRole.superAdmin, permission: Permission.approveOrganization),
      isTrue,
    );
    expect(decide(globalRole: GlobalRole.superAdmin, permission: Permission.donate), isFalse);
  });
}
