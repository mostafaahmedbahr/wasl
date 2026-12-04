import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wasl/core/auth/data/auth_error_mapper.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/login/data/models/login_credentials.dart';
import 'package:wasl/features/login/data/repos/login_repository.dart';

/// Firebase-backed sign-in adapter.
///
/// A session is only valid when its linked `users/{uid}` profile exists; a
/// missing profile signs the credential out so the form is shown again, and a
/// suspended account (`status == suspended`, set by the app admin) is signed
/// out with `account_suspended`.
class FirebaseLoginRepository implements LoginRepository {
  const FirebaseLoginRepository(this._auth, this._firestore);

  static const String _users = 'users';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<AppUser?> currentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final profile = await _readProfile(user.uid);
      if (profile == null || profile.isSuspended) {
        await _signOutQuietly();
        return null;
      }
      return profile;
    } catch (_) {
      // A restored session must never block the login form.
      return null;
    }
  }

  @override
  Future<AppUser> signIn(LoginCredentials credentials) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: credentials.normalizedEmail,
        password: credentials.password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('invalid_credentials');
      }

      final profile = await _readProfile(user.uid);
      if (profile == null) {
        await _signOutQuietly();
        throw const AuthFailure('profile_missing');
      }
      if (profile.isSuspended) {
        await _signOutQuietly();
        throw const AuthFailure('account_suspended');
      }
      return profile;
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(AuthErrorMapper.fromAuth(error.code));
    } on FirebaseException catch (error) {
      await _signOutQuietly();
      throw AuthFailure(AuthErrorMapper.fromFirestore(error.code));
    } on AuthFailure {
      rethrow;
    } catch (_) {
      await _signOutQuietly();
      throw const AuthFailure('unknown');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(AuthErrorMapper.fromAuth(error.code));
    } catch (_) {
      throw const AuthFailure('sign_out_failed');
    }
  }

  Future<AppUser?> _readProfile(String uid) async {
    final snapshot = await _firestore.collection(_users).doc(uid).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    return AppUser.fromMap(uid: uid, data: data);
  }

  Future<void> _signOutQuietly() async {
    try {
      await _auth.signOut();
    } catch (_) {
      // The caller already has a user-facing error to show.
    }
  }
}
