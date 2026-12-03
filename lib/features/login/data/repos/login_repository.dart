import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/features/login/data/models/login_credentials.dart';

/// Sign-in, session restore and sign-out contract for the login feature.
abstract interface class LoginRepository {
  /// Signed-in profile, or null when there is no session. Never throws so the
  /// login screen can fall back to the form when the network is unavailable.
  Future<AppUser?> currentUser();

  Future<AppUser> signIn(LoginCredentials credentials);

  Future<void> signOut();
}
