import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/error/failure.dart';
import '../../../features/access/domain/entities/permissions.dart';
import '../../organizations/domain/repositories/membership_repository.dart';
import '../domain/entities/app_user.dart';
import '../domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._db, this._memberships);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final MembershipRepository _memberships;

  AppUser? _current;

  @override
  AppUser? get currentUser => _current;

  @override
  Stream<AppUser?> watchAuthState() =>
      _auth.authStateChanges().asyncMap(_mapUser);

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = await _mapUser(credential.user);
      if (user == null) {
        throw const AuthenticationFailure('missing_profile');
      }
      return user;
    } on FirebaseAuthException {
      throw const AuthenticationFailure('invalid_credentials');
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  Future<AppUser?> _mapUser(User? firebaseUser) async {
    if (firebaseUser == null) {
      _current = null;
      return null;
    }

    final doc = await _db.collection('users').doc(firebaseUser.uid).get();
    final data = doc.data();
    if (data == null) return null;

    final uid = firebaseUser.uid;
    final memberships = await _memberships.membershipsFor(uid);
    final membership = memberships.isEmpty ? null : memberships.first;

    _current = AppUser(
      uid: uid,
      email: firebaseUser.email ?? '',
      displayName: data['displayName'] as String? ?? '',
      globalRole: GlobalRoleX.fromBackend(data['globalRole'] as String?),
      status: data['status'] == 'suspended'
          ? UserAccountStatus.suspended
          : UserAccountStatus.active,
      orgId: membership?.orgId,
      orgRole: membership?.role,
      scopes: membership?.scopes ?? const {},
    );
    return _current;
  }
}
