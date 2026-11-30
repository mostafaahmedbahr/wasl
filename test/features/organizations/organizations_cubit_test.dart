import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/services/permissions.dart';
import 'package:wasl/features/login/data/models/app_user.dart';
import 'package:wasl/features/login/data/repos_impl/in_memory_auth_repository.dart';
import 'package:wasl/features/organizations/data/models/organization.dart';
import 'package:wasl/features/organizations/data/repos_impl/in_memory_membership_repository.dart';
import 'package:wasl/features/organizations/data/repos_impl/in_memory_organization_repository.dart';
import 'package:wasl/features/organizations/presentation/cubit/organizations_cubit.dart';
import 'package:wasl/features/organizations/presentation/states/organizations_state.dart';

void main() {
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  OrganizationsCubit buildCubit(AppUser user) {
    final auth = InMemoryAuthRepository(initialUser: user);
    final organizations = InMemoryOrganizationRepository();
    final memberships = InMemoryMembershipRepository();
    return OrganizationsCubit(
      organizations: organizations,
      memberships: memberships,
      auth: auth,
    );
  }

  test('super admin can approve a pending organization', () async {
    final cubit = buildCubit(const AppUser(
      uid: 'admin',
      email: 'admin@wasl.eg',
      globalRole: GlobalRole.superAdmin,
    ));
    addTearDown(cubit.close);
    await settle();

    expect(cubit.canApprove, isTrue);
    await cubit.approve('demo-org-2');

    final approved = cubit.state.organizations.firstWhere(
      (org) => org.id == 'demo-org-2',
    );
    expect(approved.status, OrganizationStatus.approved);
    expect(cubit.state.message, 'org_approved');
  });

  test('donor cannot approve an organization', () async {
    final cubit = buildCubit(const AppUser(
      uid: 'donor',
      email: 'donor@wasl.eg',
      globalRole: GlobalRole.donor,
    ));
    addTearDown(cubit.close);
    await settle();

    await cubit.approve('demo-org-2');

    expect(cubit.state.error, 'no_permission');
    expect(
      cubit.state.organizations
          .firstWhere((org) => org.id == 'demo-org-2')
          .status,
      OrganizationStatus.pending,
    );
  });

  test('org admin can assign staff in their own approved org', () async {
    final cubit = buildCubit(const AppUser(
      uid: 'demo-org',
      email: 'org@wasl.eg',
      globalRole: GlobalRole.none,
      orgId: 'demo-org-1',
      orgRole: OrgRole.orgAdmin,
      organizationApproved: true,
    ));
    addTearDown(cubit.close);
    await settle();

    expect(cubit.canManageStaff, isTrue);
    final before = cubit.state.memberships.length;
    await cubit.assignStaff(
      uid: 'new-staff',
      orgId: 'demo-org-1',
      role: OrgRole.orgStaff,
      scopes: const {AppScope.registryViewer},
    );

    expect(cubit.state.memberships.length, before + 1);
    expect(cubit.state.message, 'membership_changed');
  });

  test('unapproved org cannot manage staff', () async {
    final cubit = buildCubit(const AppUser(
      uid: 'org',
      email: 'org@wasl.eg',
      globalRole: GlobalRole.none,
      orgId: 'demo-org-1',
      orgRole: OrgRole.orgAdmin,
      organizationApproved: false,
    ));
    addTearDown(cubit.close);
    await settle();

    await cubit.assignStaff(
      uid: 'new-staff',
      orgId: 'demo-org-1',
      role: OrgRole.orgStaff,
      scopes: const {AppScope.registryViewer},
    );

    expect(cubit.state.error, 'no_permission');
    expect(cubit.state.status, OrganizationsStatus.ready);
  });
}
