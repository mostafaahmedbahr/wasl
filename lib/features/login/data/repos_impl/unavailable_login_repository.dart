import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/login/data/models/login_credentials.dart';
import 'package:wasl/features/login/data/repos/login_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableLoginRepository implements LoginRepository {
  const UnavailableLoginRepository();

  @override
  Future<AppUser?> currentUser() async => null;

  @override
  Future<AppUser> signIn(LoginCredentials credentials) async =>
      throw const AuthFailure('firebase_unavailable');

  @override
  Future<void> signOut() async {}
}
