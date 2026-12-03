/// Email submitted to the neutral password-reset flow (REG-11).
class PasswordResetRequest {
  const PasswordResetRequest(this.email);

  final String email;

  String get normalizedEmail => email.trim().toLowerCase();
}
