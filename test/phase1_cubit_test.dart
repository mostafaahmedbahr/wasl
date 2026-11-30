import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/access/domain/entities/permissions.dart';
import 'package:wasl/features/audit/domain/entities/audit_event.dart';
import 'package:wasl/features/audit/domain/repositories/audit_repository.dart';
import 'package:wasl/features/auth/domain/entities/app_user.dart';
import 'package:wasl/features/auth/domain/repositories/auth_repository.dart';
import 'package:wasl/features/auth/domain/usecases/sign_in.dart';
import 'package:wasl/features/auth/domain/usecases/sign_out.dart';
import 'package:wasl/features/auth/domain/usecases/watch_auth.dart';
import 'package:wasl/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:wasl/features/auth/presentation/cubit/auth_state.dart';
import 'package:wasl/features/organizations/domain/entities/org_membership.dart';
import 'package:wasl/features/organizations/domain/entities/organization.dart';
import 'package:wasl/features/organizations/domain/repositories/membership_repository.dart';
import 'package:wasl/features/organizations/domain/repositories/organization_repository.dart';
import 'package:wasl/features/organizations/presentation/cubit/organizations_cubit.dart';

Future<void> tick() => Future<void>.delayed(const Duration(milliseconds: 10));

AppUser makeUser({
  GlobalRole globalRole = GlobalRole.superAdmin,
  OrgRole? orgRole,
  String? orgId,
}) {
  return AppUser(
    uid: 'u-test',
    email: 'test@wasl.eg',
    displayName: 'test',
    globalRole: globalRole,
    status: UserAccountStatus.active,
    orgId: orgId,
    orgRole: orgRole,
    scopes: orgRole == OrgRole.orgAdmin
        ? const {AppScope.registryViewer, AppScope.registryWriter}
        : const {},
  );
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository([this._user]);

  AppUser? _user;
  late final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast(
    onListen: () => _controller.add(_user),
  );

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> watchAuthState() => _controller.stream;

  @override
  Future<AppUser> signIn({required String email, required String password}) async {
    if (password == 'wrong') {
      throw const AuthenticationFailure('invalid_credentials');
    }
    _user = _user ?? makeUser(globalRole: GlobalRole.donor);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }

  void dispose() => _controller.close();
}

class FakeOrganizationRepository implements OrganizationRepository {
  final List<Organization> _organizations = [
    const Organization(
      id: 'o-1',
      nameAr: 'جمعية النور',
      nameEn: 'Al Noor',
      status: OrganizationStatus.approved,
      governorate: 'القاهرة',
      area: 'المقطم',
    ),
    const Organization(
      id: 'o-2',
      nameAr: 'جمعية الأمل',
      nameEn: 'Al Amal',
      status: OrganizationStatus.pending,
      governorate: 'الجيزة',
      area: 'الهرم',
    ),
  ];

  late final StreamController<List<Organization>> _controller =
      StreamController<List<Organization>>.broadcast(
    onListen: () => _controller.add(List.unmodifiable(_organizations)),
  );

  List<Organization> get organizations => List.unmodifiable(_organizations);

  @override
  Stream<List<Organization>> watchOrganizations() => _controller.stream;

  @override
  Future<void> approve({required String orgId, required String approvedBy}) async {
    _update(orgId, OrganizationStatus.approved);
  }

  @override
  Future<void> suspend({required String orgId, required String reason}) async {
    _update(orgId, OrganizationStatus.suspended);
  }

  void _update(String orgId, OrganizationStatus status) {
    final index = _organizations.indexWhere((org) => org.id == orgId);
    if (index < 0) return;
    _organizations[index] = _organizations[index].copyWith(status: status);
    _controller.add(List.unmodifiable(_organizations));
  }

  void dispose() => _controller.close();
}

class FakeMembershipRepository implements MembershipRepository {
  final List<OrgMembership> _items = [];
  late final StreamController<List<OrgMembership>> _controller =
      StreamController<List<OrgMembership>>.broadcast(
    onListen: () => _controller.add(List.unmodifiable(_items)),
  );

  @override
  Stream<List<OrgMembership>> watchMemberships(String orgId) => _controller.stream;

  @override
  Future<List<OrgMembership>> membershipsFor(String uid) async => List.unmodifiable(
        _items.where((item) => item.uid == uid && item.active),
      );

  @override
  Future<void> assign({
    required String uid,
    required String orgId,
    required OrgRole role,
    required Set<AppScope> scopes,
  }) async {
    _items.add(
      OrgMembership(
        id: 'm-${_items.length + 1}',
        uid: uid,
        orgId: orgId,
        role: role,
        scopes: scopes,
        active: true,
      ),
    );
    _controller.add(List.unmodifiable(_items));
  }

  @override
  Future<void> revoke(String membershipId) async {
    final index = _items.indexWhere((item) => item.id == membershipId);
    if (index < 0) return;
    _items[index] = _items[index].copyWith(active: false);
    _controller.add(List.unmodifiable(_items));
  }

  void dispose() => _controller.close();
}

class FakeAuditRepository implements AuditRepository {
  final List<AuditEvent> _events = [];
  late final StreamController<List<AuditEvent>> _controller =
      StreamController<List<AuditEvent>>.broadcast(
    onListen: () => _controller.add(List.unmodifiable(_events)),
  );

  List<AuditEvent> get events => List.unmodifiable(_events);

  @override
  Future<void> record(AuditEvent event) async {
    _events.add(event);
    _controller.add(List.unmodifiable(_events));
  }

  @override
  Stream<List<AuditEvent>> watchRecent({int limit = 20}) => _controller.stream;

  void dispose() => _controller.close();
}

void main() {
  group('AuthCubit', () {
    test('start observes auth state and sign in authenticates', () async {
      final repository = FakeAuthRepository();
      final cubit = AuthCubit(
        signIn: SignIn(repository),
        watchAuth: WatchAuth(repository),
        signOut: SignOut(repository),
      );
      cubit.start();
      await tick();
      expect(cubit.state, isA<AuthUnauthenticated>());

      await cubit.signIn(email: 'test@wasl.eg', password: 'ok');
      expect(cubit.state, isA<AuthAuthenticated>());
      expect((cubit.state as AuthAuthenticated).user.globalRole, GlobalRole.donor);

      await cubit.close();
      repository.dispose();
    });

    test('invalid credentials produce an error state', () async {
      final repository = FakeAuthRepository();
      final cubit = AuthCubit(
        signIn: SignIn(repository),
        watchAuth: WatchAuth(repository),
        signOut: SignOut(repository),
      );
      cubit.start();
      await cubit.signIn(email: 'test@wasl.eg', password: 'wrong');
      expect(cubit.state, isA<AuthError>());
      expect((cubit.state as AuthError).message, 'invalid_credentials');
      await cubit.close();
      repository.dispose();
    });
  });

  group('OrganizationsCubit', () {
    test('super admin approves an organization and writes an audit event', () async {
      final auth = FakeAuthRepository(makeUser());
      final organizations = FakeOrganizationRepository();
      final memberships = FakeMembershipRepository();
      final audit = FakeAuditRepository();
      final cubit = OrganizationsCubit(
        organizations: organizations,
        memberships: memberships,
        audit: audit,
        auth: auth,
      );
      cubit.watchWorkspace('o-1');
      await tick();
      await cubit.approve('o-2');
      await tick();

      expect(
        organizations.organizations
            .firstWhere((org) => org.id == 'o-2')
            .status,
        OrganizationStatus.approved,
      );
      expect(audit.events.map((event) => event.event), contains('ORG_APPROVED'));
      expect(cubit.state.message, 'org_approved');

      await cubit.close();
      auth.dispose();
      organizations.dispose();
      memberships.dispose();
      audit.dispose();
    });

    test('donor cannot approve and no audit event is created', () async {
      final auth = FakeAuthRepository(makeUser(globalRole: GlobalRole.donor));
      final organizations = FakeOrganizationRepository();
      final memberships = FakeMembershipRepository();
      final audit = FakeAuditRepository();
      final cubit = OrganizationsCubit(
        organizations: organizations,
        memberships: memberships,
        audit: audit,
        auth: auth,
      );
      cubit.watchWorkspace('o-1');
      await tick();
      await cubit.approve('o-2');
      await tick();

      expect(cubit.state.error, 'no_permission');
      expect(
        organizations.organizations
            .firstWhere((org) => org.id == 'o-2')
            .status,
        OrganizationStatus.pending,
      );
      expect(audit.events, isEmpty);

      await cubit.close();
      auth.dispose();
      organizations.dispose();
      memberships.dispose();
      audit.dispose();
    });

    test('org admin assigns staff and the change is audited', () async {
      final auth = FakeAuthRepository(
        makeUser(orgRole: OrgRole.orgAdmin, orgId: 'o-1'),
      );
      final organizations = FakeOrganizationRepository();
      final memberships = FakeMembershipRepository();
      final audit = FakeAuditRepository();
      final cubit = OrganizationsCubit(
        organizations: organizations,
        memberships: memberships,
        audit: audit,
        auth: auth,
      );
      cubit.watchWorkspace('o-1');
      await tick();
      await cubit.assignStaff(
        uid: 'u-new',
        orgId: 'o-1',
        role: OrgRole.orgStaff,
        scopes: const {AppScope.registryViewer},
      );
      await tick();

      expect(await memberships.membershipsFor('u-new'), hasLength(1));
      expect(audit.events.map((event) => event.event), contains('MEMBERSHIP_CHANGED'));

      await cubit.close();
      auth.dispose();
      organizations.dispose();
      memberships.dispose();
      audit.dispose();
    });
  });
}
