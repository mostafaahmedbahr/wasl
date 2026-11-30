import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/features/access/domain/entities/permissions.dart';
import 'package:wasl/features/access/domain/services/permission_resolver.dart';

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

  group('negative cases', () {
    test('donor can only donate', () {
      expect(decide(globalRole: GlobalRole.donor, permission: Permission.donate), isTrue);
      expect(
        decide(globalRole: GlobalRole.donor, permission: Permission.viewHouseholdFull),
        isFalse,
      );
      expect(
        decide(globalRole: GlobalRole.donor, permission: Permission.approveOrganization),
        isFalse,
      );
      expect(decide(globalRole: GlobalRole.none, permission: Permission.donate), isFalse);
    });

    test('unapproved organization cannot write', () {
      expect(
        decide(
          globalRole: GlobalRole.none,
          orgRole: OrgRole.orgAdmin,
          organizationApproved: false,
          permission: Permission.createHousehold,
        ),
        isFalse,
      );
    });

    test('revoked membership has no operational permission', () {
      expect(
        decide(
          globalRole: GlobalRole.none,
          orgRole: OrgRole.orgStaff,
          membershipActive: false,
          scopes: const {AppScope.identitySearch},
          permission: Permission.searchIdentity,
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
      expect(
        decide(
          globalRole: GlobalRole.none,
          orgRole: OrgRole.orgStaff,
          scopes: const {AppScope.approvalDecider},
          permission: Permission.decideEdit,
          ownerOrgId: 'o-1',
        ),
        isTrue,
      );
    });

    test('researcher cannot perform final writes', () {
      expect(
        decide(
          globalRole: GlobalRole.none,
          orgRole: OrgRole.fieldResearcher,
          scopes: const {AppScope.identitySearch},
          permission: Permission.searchIdentity,
        ),
        isTrue,
      );
      expect(
        decide(
          globalRole: GlobalRole.none,
          orgRole: OrgRole.fieldResearcher,
          scopes: const {AppScope.identitySearch},
          permission: Permission.createHousehold,
        ),
        isFalse,
      );
      expect(
        decide(
          globalRole: GlobalRole.none,
          orgRole: OrgRole.fieldResearcher,
          scopes: const {AppScope.identitySearch},
          permission: Permission.viewHouseholdFull,
        ),
        isFalse,
      );
    });
  });

  group('positive cases', () {
    test('super admin can govern but cannot donate', () {
      expect(
        decide(globalRole: GlobalRole.superAdmin, permission: Permission.approveOrganization),
        isTrue,
      );
      expect(
        decide(globalRole: GlobalRole.superAdmin, permission: Permission.viewAudit),
        isTrue,
      );
      expect(decide(globalRole: GlobalRole.superAdmin, permission: Permission.donate), isFalse);
    });

    test('org admin manages staff but does not approve organizations', () {
      expect(
        decide(globalRole: GlobalRole.none, orgRole: OrgRole.orgAdmin, permission: Permission.manageOrgStaff),
        isTrue,
      );
      expect(
        decide(globalRole: GlobalRole.none, orgRole: OrgRole.orgAdmin, permission: Permission.approveOrganization),
        isFalse,
      );
      expect(
        decide(globalRole: GlobalRole.none, orgRole: OrgRole.orgAdmin, permission: Permission.viewHouseholdFull),
        isTrue,
      );
    });

    test('staff permissions come from scopes', () {
      expect(
        decide(
          globalRole: GlobalRole.none,
          orgRole: OrgRole.orgStaff,
          scopes: const {AppScope.aidWriter},
          permission: Permission.recordAid,
        ),
        isTrue,
      );
      expect(
        decide(
          globalRole: GlobalRole.none,
          orgRole: OrgRole.orgStaff,
          scopes: const {},
          permission: Permission.recordAid,
        ),
        isFalse,
      );
    });
  });
}
