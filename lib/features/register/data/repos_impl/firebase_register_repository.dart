import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wasl/core/auth/data/auth_error_mapper.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/register/data/models/registration_draft.dart';
import 'package:wasl/features/register/data/repos/register_repository.dart';

/// Firebase-backed sign-up adapter.
///
/// Creates exactly one Auth credential and one linked `users/{uid}` profile
/// (with the pending charity profile nested inside it). If the profile write
/// fails, the fresh credential is rolled back so the email can be retried
/// without a dangling account.
class FirebaseRegisterRepository implements RegisterRepository {
  const FirebaseRegisterRepository(this._auth, this._firestore);

  static const String _users = 'users';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<AppUser> register(RegistrationDraft draft) async {
    UserCredential? credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: draft.normalizedEmail,
        password: draft.password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('profile_write_failed');
      }

      final document = draft.toUserDocument(now: DateTime.now());
      await _firestore.collection(_users).doc(user.uid).set(document);

      return AppUser.fromMap(uid: user.uid, data: document);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(AuthErrorMapper.fromAuth(error.code));
    } on FirebaseException catch (error) {
      await _deleteFreshCredential(credential);
      throw AuthFailure(AuthErrorMapper.fromFirestore(error.code));
    } on AuthFailure {
      await _deleteFreshCredential(credential);
      rethrow;
    } catch (_) {
      await _deleteFreshCredential(credential);
      throw const AuthFailure('profile_write_failed');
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

  Future<void> _deleteFreshCredential(UserCredential? credential) async {
    try {
      await credential?.user?.delete();
    } catch (_) {
      // Best-effort rollback; the surfaced error is the profile write.
    }
  }
}
