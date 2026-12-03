import 'package:firebase_auth/firebase_auth.dart';
import 'package:wasl/features/forgot_password/data/repos/reset_password_repository.dart';
import 'package:wasl/features/forgot_password/data/repos_impl/firebase_reset_password_repository.dart';
import 'package:wasl/features/forgot_password/data/repos_impl/unavailable_reset_password_repository.dart';

/// Builds the password-reset adapter once Firebase is ready.
ResetPasswordRepository createResetPasswordRepository({
  required bool firebaseReady,
}) {
  if (!firebaseReady) return const UnavailableResetPasswordRepository();

  try {
    return FirebaseResetPasswordRepository(FirebaseAuth.instance);
  } catch (_) {
    return const UnavailableResetPasswordRepository();
  }
}
