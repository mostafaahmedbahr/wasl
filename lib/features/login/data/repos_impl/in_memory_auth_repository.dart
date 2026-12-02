import 'dart:async';

import '../../../../core/error/failure.dart';
import '../../../../core/services/demo_session_storage.dart';
import '../../../../core/services/permissions.dart';
import '../models/app_user.dart';
import '../models/sign_up_request.dart';
import '../repos/auth_repository.dart';

/// Deterministic demo accounts documented in README.md. No Firebase required.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository({
    AppUser? initialUser,
    Future<DemoSessionStorage>? storage,
  }) : _storageFuture = storage,
       _current = initialUser;

  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();
  final Map<String, DemoAccount> _registered = <String, DemoAccount>{};
  final Future<DemoSessionStorage>? _storageFuture;
  DemoSessionStorage? _storage;
  Future<void>? _restoreFuture;
  AppUser? _current;

  /// Restores accounts created on this device and the last active session.
  /// Restoring is started lazily so plugin initialization never blocks startup.
  Future<void> restoreSession() => _restoreFuture ??= _restore();

  Future<void> _restore() async {
    final future = _storageFuture;
    if (future == null) return;
    try {
      final store = await future;
      _storage = store;
      _registered.addAll(store.readAccounts());
      final user = store.readSession();
      if (user != null) _current = user;
    } catch (_) {
      // Persistence is optional; demo mode still works in memory.
    }
  }

  /// Locally stored profile snapshots. Phone numbers are already masked here.
  final Map<String, Map<String, dynamic>> _registeredProfiles =
      <String, Map<String, dynamic>>{};

  static final Map<String, DemoAccount> _accounts = {
    'admin@wasl.eg': DemoAccount(
      password: 'Admin123!',
      user: AppUser(
        uid: 'demo-admin',
        email: 'admin@wasl.eg',
        displayName: 'WASL Admin',
        globalRole: GlobalRole.superAdmin,
      ),
    ),
    'org@wasl.eg': DemoAccount(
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
    'staff@wasl.eg': DemoAccount(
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
    'researcher@wasl.eg': DemoAccount(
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
    'donor@wasl.eg': DemoAccount(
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
    await restoreSession();
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<AppUser?> currentUser() async {
    await restoreSession();
    return _current;
  }

  Future<void> _saveSession(AppUser user) async {
    final store = _storage;
    if (store != null) {
      await store.saveSession(user);
      return;
    }
    final future = _storageFuture;
    if (future == null) return;
    unawaited(
      future
          .then((ready) async {
            if (_current?.uid == user.uid) await ready.saveSession(user);
          })
          .catchError((_) {}),
    );
  }

  Future<void> _saveAccount(String email, String password, AppUser user) async {
    final store = _storage;
    if (store != null) {
      await store.saveAccount(email: email, password: password, user: user);
      return;
    }
    final future = _storageFuture;
    if (future == null) return;
    unawaited(
      future
          .then(
            (ready) =>
                ready.saveAccount(email: email, password: password, user: user),
          )
          .catchError((_) {}),
    );
  }

  Future<void> _clearSession() async {
    final store = _storage;
    if (store != null) {
      await store.clearSession();
      return;
    }
    final future = _storageFuture;
    if (future == null) return;
    unawaited(future.then((ready) => ready.clearSession()).catchError((_) {}));
  }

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
    await _saveSession(account.user);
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
    if (_accounts.containsKey(normalized) ||
        _registered.containsKey(normalized)) {
      throw const AuthenticationFailure('email-already-in-use');
    }

    final uid = 'demo-user-${_registered.length + 1}';
    final now = DateTime.now();
    _registeredProfiles[normalized] = <String, dynamic>{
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
    _registered[normalized] = DemoAccount(
      password: request.password,
      user: user,
    );
    await _saveAccount(normalized, request.password, user);
    _current = user;
    await _saveSession(user);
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
    await _clearSession();
    _controller.add(null);
  }

  Future<void> close() => _controller.close();
}
