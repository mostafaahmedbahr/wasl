import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../repos/auth_repository.dart';
import '../models/app_user.dart';

/// Real authentication adapter. Roles come from ID-token custom claims which
/// are issued by the Admin SDK, never from a client-side write.
class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<AppUser?> authStateChanges() =>
      _auth.authStateChanges().asyncMap(_mapUser);

  @override
  Future<AppUser?> currentUser() => _mapUser(_auth.currentUser);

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
        throw const AuthenticationFailure('invalid_credentials');
      }
      return user;
    } on FirebaseAuthException catch (error) {
      throw AuthenticationFailure(error.code);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      throw AuthenticationFailure(error.code);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  Future<AppUser?> _mapUser(User? user) async {
    if (user == null) return null;
    final token = await user.getIdTokenResult();
    return AppUser.fromClaims(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      claims: token.claims ?? const {},
    );
  }
}
