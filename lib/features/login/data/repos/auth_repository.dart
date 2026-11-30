import '../models/app_user.dart';

/// Authentication contract. Implementations live under `repos_impl`.
abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();

  Future<AppUser?> currentUser();

  Future<AppUser> signIn({required String email, required String password});

  Future<void> signOut();
}
