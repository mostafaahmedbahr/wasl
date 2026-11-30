import 'dart:async';

import '../../../../core/error/failure.dart';
import '../../../../core/services/permissions.dart';
import '../repos/auth_repository.dart';
import '../models/app_user.dart';

/// Deterministic demo accounts documented in README.md. No Firebase required.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository({AppUser? initialUser}) : _current = initialUser;

  final StreamController<AppUser?> _controller = StreamController<
      AppUser?>.broadcast();
  AppUser? _current;

  static final Map<String, _DemoAccount> _accounts = {
    'admin@wasl.eg': _DemoAccount(
      password: 'Admin123!',
      user: AppUser(
        uid: 'demo-admin',
        email: 'admin@wasl.eg',
        displayName: 'WASL Admin',
        globalRole: GlobalRole.superAdmin,
      ),
    ),
    'org@wasl.eg': _DemoAccount(
      password: 'Org123!',
      user: AppUser(
        uid: 'demo-org',
        email: 'org@wasl.eg',
        displayName: 'جمعية الأمل',
        globalRole: GlobalRole.none,
        orgId: 'demo-org-1',
        orgRole: OrgRole.orgAdmin,
        organizationApproved: true,
        scopes: const {
          AppScope.registryViewer,
          AppScope.registryWriter,
          AppScope.identitySearch,
          AppScope.aidWriter,
          AppScope.needsManager,
          AppScope.editRequester,
          AppScope.approvalDecider,
          AppScope.reportsViewer,
        },
      ),
    ),
    'staff@wasl.eg': _DemoAccount(
      password: 'Staff123!',
      user: AppUser(
        uid: 'demo-staff',
        email: 'staff@wasl.eg',
        displayName: 'موظف الجمعية',
        globalRole: GlobalRole.none,
        orgId: 'demo-org-1',
        orgRole: OrgRole.orgStaff,
        organizationApproved: true,
        scopes: const {
          AppScope.registryViewer,
          AppScope.registryWriter,
          AppScope.identitySearch,
          AppScope.aidWriter,
          AppScope.needsManager,
          AppScope.editRequester,
        },
      ),
    ),
    'researcher@wasl.eg': _DemoAccount(
      password: 'Research123!',
      user: AppUser(
        uid: 'demo-researcher',
        email: 'researcher@wasl.eg',
        displayName: 'باحث ميداني',
        globalRole: GlobalRole.none,
        orgId: 'demo-org-1',
        orgRole: OrgRole.fieldResearcher,
        organizationApproved: true,
        scopes: const {AppScope.identitySearch},
      ),
    ),
    'donor@wasl.eg': _DemoAccount(
      password: 'Donor123!',
      user: AppUser(
        uid: 'demo-donor',
        email: 'donor@wasl.eg',
        displayName: 'متبرع',
        globalRole: GlobalRole.donor,
      ),
    ),
  };

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<AppUser?> currentUser() async => _current;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final account = _accounts[normalized];
    if (account == null || account.password != password) {
      throw const AuthenticationFailure('invalid_credentials');
    }
    _current = account.user;
    _controller.add(_current);
    return account.user;
  }

  @override
  Future<AppUser> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (!normalized.contains('@') || password.isEmpty) {
      throw const ValidationFailure('empty_fields');
    }
    if (_accounts.containsKey(normalized)) {
      throw const AuthenticationFailure('email-already-in-use');
    }
    final name = displayName?.trim();
    final user = AppUser(
      uid: 'demo-user-${DateTime.now().microsecondsSinceEpoch}',
      email: normalized,
      displayName: (name == null || name.isEmpty) ? null : name,
      globalRole: GlobalRole.donor,
    );
    _current = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    if (!normalized.contains('@')) {
      throw const ValidationFailure('invalid-email');
    }
    // Demo mode does not send real email; Firebase mode does.
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _controller.add(null);
  }

  Future<void> close() => _controller.close();
}

class _DemoAccount {
  const _DemoAccount({required this.password, required this.user});

  final String password;
  final AppUser user;
}
