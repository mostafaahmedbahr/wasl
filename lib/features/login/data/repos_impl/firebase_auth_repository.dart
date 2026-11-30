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
  Future<AppUser> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthenticationFailure('invalid_credentials');
      }
      final name = displayName?.trim();
      if (name != null && name.isNotEmpty) {
        await user.updateDisplayName(name);
        await user.reload();
      }
      final mapped = await _mapUser(_auth.currentUser ?? user);
      if (mapped == null) {
        throw const AuthenticationFailure('invalid_credentials');
      }
      return mapped;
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
