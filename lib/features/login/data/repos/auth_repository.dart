import '../models/app_user.dart';
import '../models/sign_up_request.dart';

/// Authentication contract. Implementations live under `repos_impl`.
abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();

  Future<AppUser?> currentUser();

  Future<AppUser> signIn({required String email, required String password});

  /// Creates the credentials only. Profile documents and roles are written by
  /// a trusted backend (Admin SDK / Cloud Function), never by the client.
  Future<AppUser> signUp(SignUpRequest request);

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}
