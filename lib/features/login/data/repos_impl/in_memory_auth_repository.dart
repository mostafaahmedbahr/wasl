import 'dart:async';

import '../../../../core/error/failure.dart';
import '../../../../core/services/permissions.dart';
import '../models/app_user.dart';
import '../models/sign_up_request.dart';
import '../repos/auth_repository.dart';

/// Deterministic demo accounts documented in README.md. No Firebase required.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository({AppUser? initialUser}) : _current = initialUser;

  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();
  final Map<String, _DemoAccount> _registered = <String, _DemoAccount>{};
  AppUser? _current;

  /// Locally stored profile snapshots. Phone numbers are already masked here.
  final Map<String, Map<String, dynamic>> registeredProfiles =
      <String, Map<String, dynamic>>{};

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
    final account = _accounts[normalized] ?? _registered[normalized];
    if (account == null || account.password != password) {
      throw const AuthenticationFailure('invalid_credentials');
    }
    _current = account.user;
    _controller.add(_current);
    return account.user;
  }

  @override
  Future<AppUser> signUp(SignUpRequest request) async {
    final normalized = request.email.trim().toLowerCase();
    final validationError = request.validationError();
    if (validationError != null) {
      throw ValidationFailure(validationError);
    }
    if (_accounts.containsKey(normalized) || _registered.containsKey(normalized)) {
      throw const AuthenticationFailure('email-already-in-use');
    }

    final uid = 'demo-user-${_registered.length + 1}';
    final now = DateTime.now();
    registeredProfiles[normalized] = <String, dynamic>{
      'user': request.toUserDocument(uid: uid, now: now),
      if (!request.isDonor)
        'organization': request.toOrganizationDocument(
          createdByUid: uid,
          now: now,
        ),
    };

    final user = AppUser(
      uid: uid,
      email: normalized,
      displayName: request.displayName.trim(),
      // In demo mode the intent is reflected locally; in Firebase mode roles
      // always come from Admin SDK claims.
      globalRole: request.isDonor ? GlobalRole.donor : GlobalRole.none,
    );
    _registered[normalized] = _DemoAccount(password: request.password, user: user);
    _current = user;
    _controller.add(_current);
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
