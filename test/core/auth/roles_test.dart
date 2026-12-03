import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/auth/data/models/role_permissions.dart';

void main() {
  group('UserRoles.fromClaims', () {
    test('parses the new org roles', () {
      final roles = UserRoles.fromClaims({
        'globalRole': 'NONE',
        'orgId': 'org-1',
        'orgRoles': ['CASE_REVIEWER', 'AID_OFFICER'],
      });
      expect(roles.orgId, 'org-1');
      expect(roles.orgRoles, {OrgRole.caseReviewer, OrgRole.aidOfficer});
      expect(roles.isOrgMember, isTrue);
    });

    test('maps legacy ORG_STAFF and FIELD_RESEARCHER claims', () {
      final roles = UserRoles.fromClaims({
        'orgId': 'org-1',
        'orgRoles': ['ORG_STAFF', 'FIELD_RESEARCHER', 'SOMETHING_ELSE'],
      });
      expect(roles.orgRoles, {
        OrgRole.registrationClerk,
        OrgRole.socialResearcher,
      });
    });

    test('accepts a single role string and missing claims', () {
      expect(
        UserRoles.fromClaims({'orgId': 'o', 'orgRoles': 'ORG_ADMIN'}).orgRoles,
        {OrgRole.orgAdmin},
      );
      final empty = UserRoles.fromClaims(null);
      expect(empty.globalRole, GlobalRole.none);
      expect(empty.isOrgMember, isFalse);
    });
  });

  group('RolePermissions', () {
    UserRoles org(OrgRole role) => UserRoles(orgId: 'org-1', orgRoles: {role});

    test('only org admins approve, archive and manage members', () {
      for (final role in OrgRole.values) {
        final isAdmin = role == OrgRole.orgAdmin;
        expect(
          RolePermissions.can(org(role), CasePermission.approve),
          isAdmin,
          reason: role.name,
        );
        expect(RolePermissions.can(org(role), CasePermission.archive), isAdmin);
        expect(
          RolePermissions.can(org(role), CasePermission.manageMembers),
          isAdmin,
        );
      }
    });

    test('each operational role gets its own duty', () {
      expect(
        RolePermissions.can(
          org(OrgRole.registrationClerk),
          CasePermission.create,
        ),
        isTrue,
      );
      expect(
        RolePermissions.can(org(OrgRole.caseReviewer), CasePermission.review),
        isTrue,
      );
      expect(
        RolePermissions.can(org(OrgRole.aidOfficer), CasePermission.disburse),
        isTrue,
      );
      expect(
        RolePermissions.can(org(OrgRole.viewer), CasePermission.edit),
        isFalse,
      );
      expect(
        RolePermissions.can(org(OrgRole.aidOfficer), CasePermission.review),
        isFalse,
      );
    });

    test('donors and role-less users get nothing; super admins everything', () {
      const donor = UserRoles(globalRole: GlobalRole.donor);
      expect(RolePermissions.forUser(donor), isEmpty);
      expect(RolePermissions.forUser(const UserRoles()), isEmpty);
      // An org role without an orgId is not a membership.
      expect(
        RolePermissions.forUser(const UserRoles(orgRoles: {OrgRole.orgAdmin})),
        isEmpty,
      );
      expect(
        RolePermissions.forUser(
          const UserRoles(globalRole: GlobalRole.superAdmin),
        ),
        CasePermission.values.toSet(),
      );
    });
  });
}
