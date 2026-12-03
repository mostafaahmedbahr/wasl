import 'package:wasl/features/forgot_password/data/models/password_reset_request.dart';

/// Neutral password-reset contract (REG-11).
abstract interface class ResetPasswordRepository {
  /// Sends a reset link. Missing accounts are treated as success so callers
  /// never learn whether an email is registered.
  Future<void> sendPasswordReset(PasswordResetRequest request);
}
