import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/register/data/models/registration_draft.dart';
import 'package:wasl/features/register/data/repos/register_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableRegisterRepository implements RegisterRepository {
  const UnavailableRegisterRepository();

  @override
  Future<AppUser> register(RegistrationDraft draft) async =>
      throw const AuthFailure('firebase_unavailable');

  @override
  Future<void> signOut() async {}
}
