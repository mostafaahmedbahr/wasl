import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/forgot_password/data/models/password_reset_request.dart';
import 'package:wasl/features/forgot_password/data/repos/reset_password_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableResetPasswordRepository implements ResetPasswordRepository {
  const UnavailableResetPasswordRepository();

  @override
  Future<void> sendPasswordReset(PasswordResetRequest request) async =>
      throw const AuthFailure('firebase_unavailable');
}
