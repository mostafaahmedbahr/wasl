import 'dart:async';

import '../../../core/error/failure.dart';
import '../../../features/access/domain/entities/permissions.dart';
import '../../organizations/domain/repositories/membership_repository.dart';
import '../domain/entities/app_user.dart';
import '../domain/repositories/auth_repository.dart';

class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository(this._memberships);

  final MembershipRepository _memberships;
  final _controller = StreamController<AppUser?>.broadcast();

  static const Map<String, String> _passwords = {
    'admin@wasl.eg': 'Admin123!',
    'org@wasl.eg': 'Org123!',
    'staff@wasl.eg': 'Staff123!',
    'researcher@wasl.eg': 'Research123!',
    'donor@wasl.eg': 'Donor123!',
  };

  static const Map<String, String> _uids = {
    'admin@wasl.eg': 'u-admin',
    'org@wasl.eg': 'u-org-admin',
    'staff@wasl.eg': 'u-staff',
    'researcher@wasl.eg': 'u-researcher',
    'donor@wasl.eg': 'u-donor',
  };

  AppUser? _current;

  @override
  AppUser? get currentUser => _current;

  @override
  Stream<AppUser?> watchAuthState() => _controller.stream;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final expected = _passwords[normalized];
    if (expected == null || expected != password) {
      throw const AuthenticationFailure('invalid_credentials');
    }

    final uid = _uids[normalized]!;
    final globalRole = switch (normalized) {
      'admin@wasl.eg' => GlobalRole.superAdmin,
      'donor@wasl.eg' => GlobalRole.donor,
      _ => GlobalRole.none,
    };
    final memberships = await _memberships.membershipsFor(uid);
    final membership = memberships.isEmpty ? null : memberships.first;

    _current = AppUser(
      uid: uid,
      email: normalized,
      displayName: normalized.split('@').first,
      globalRole: globalRole,
      status: UserAccountStatus.active,
      orgId: membership?.orgId,
      orgRole: membership?.role,
      scopes: membership?.scopes ?? const {},
    );
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _controller.add(null);
  }

  void dispose() => _controller.close();
}
