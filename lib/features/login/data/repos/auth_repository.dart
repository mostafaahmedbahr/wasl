import '../models/app_user.dart';
import '../models/sign_up_request.dart';

/// Authentication contract. Implementations live under `repos_impl`.
abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();

  Future<AppUser?> currentUser();

  Future<AppUser> signIn({required String email, required String password});

  /// Creates the Auth credential and writes the `users/{uid}` profile, with
  /// pending charity details nested for later review.
  /// Roles and organization membership are still issued by the Admin SDK.
  Future<AppUser> signUp(SignUpRequest request);

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}
