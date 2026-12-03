/// Credentials entered on the sign-in screen.
///
/// Kept as a short-lived value object so the repository receives one validated
/// input instead of loose strings. It is never persisted.
class LoginCredentials {
  const LoginCredentials({required this.email, required this.password});

  final String email;
  final String password;

  /// Firebase Auth and Firestore compare emails case-insensitively.
  String get normalizedEmail => email.trim().toLowerCase();
}
