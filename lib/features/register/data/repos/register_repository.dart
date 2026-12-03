import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/features/register/data/models/registration_draft.dart';

/// Account creation and post-sign-up sign-out contract.
abstract interface class RegisterRepository {
  /// Creates the Auth credential and its linked `users/{uid}` profile.
  Future<AppUser> register(RegistrationDraft draft);

  Future<void> signOut();
}
