import 'package:firebase_auth/firebase_auth.dart';
import 'package:wasl/core/auth/data/auth_error_mapper.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/forgot_password/data/models/password_reset_request.dart';
import 'package:wasl/features/forgot_password/data/repos/reset_password_repository.dart';

/// Firebase-backed password-reset adapter.
class FirebaseResetPasswordRepository implements ResetPasswordRepository {
  const FirebaseResetPasswordRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Future<void> sendPasswordReset(PasswordResetRequest request) async {
    try {
      await _auth.sendPasswordResetEmail(email: request.normalizedEmail);
    } on FirebaseAuthException catch (error) {
      // Never reveal whether an account exists (REG-11).
      if (error.code == 'user-not-found') return;
      throw AuthFailure(AuthErrorMapper.fromAuth(error.code));
    } catch (_) {
      throw const AuthFailure('unknown');
    }
  }
}
