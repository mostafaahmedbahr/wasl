import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../repos/auth_repository.dart';
import '../models/app_user.dart';
import '../models/sign_up_request.dart';

/// Real authentication adapter. Creates the Auth credential and the matching
/// `users/{uid}` profile once (including pending charity details). Roles still
/// come only from Admin SDK claims.
class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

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
        email: email.trim().toLowerCase(),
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
  Future<AppUser> signUp(SignUpRequest request) async {
    final validationError = request.validationError();
    if (validationError != null) {
      throw ValidationFailure(validationError);
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: request.normalizedEmail,
        password: request.password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AuthenticationFailure('invalid_credentials');
      }
      await firebaseUser.updateDisplayName(request.displayName.trim());

      try {
        await _firestore.collection('users').doc(firebaseUser.uid).set(
              request.toRegistrationDocument(
                uid: firebaseUser.uid,
                now: DateTime.now(),
              ),
            );
      } on FirebaseException catch (_) {
        // Avoid leaving an Auth account with no Firestore profile. Retrying
        // sign-up with the same email would otherwise fail with email-in-use.
        try {
          await firebaseUser.delete();
        } catch (_) {
          // Best effort only; the original failure is what the user sees.
        }
        throw const BackendFailure('profile_write_failed');
      }

      final user = await _mapUser(firebaseUser);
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
      // Do not disclose whether an account exists for this email.
      if (error.code == 'user-not-found') return;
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
