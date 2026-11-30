import '../models/app_user.dart';

/// Authentication contract. Implementations live under `repos_impl`.
abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();

  Future<AppUser?> currentUser();

  Future<AppUser> signIn({required String email, required String password});

  /// Creates an account and signs the user in. New Firebase users have no
  /// custom claims until an administrator assigns their role.
  Future<AppUser> register({
    required String email,
    required String password,
    String? displayName,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}
