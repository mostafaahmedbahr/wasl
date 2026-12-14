import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/features/login/data/models/login_credentials.dart';

/// Sign-in, session restore and sign-out contract for the login feature.
abstract interface class LoginRepository {
  /// Signed-in profile, or null when there is no session. Network and
  /// other errors give null so the login screen falls back to the form; a
  /// stopped account (suspended, revoked staff, suspended charity) signs out
  /// and throws an `AuthFailure` with the reason, for the form to show.
  Future<AppUser?> currentUser();

  Future<AppUser> signIn(LoginCredentials credentials);

  Future<void> signOut();
}
