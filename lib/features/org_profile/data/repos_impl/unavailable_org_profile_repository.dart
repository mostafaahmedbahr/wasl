import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/org_profile/data/models/org_profile.dart';
import 'package:wasl/features/org_profile/data/repos/org_profile_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableOrgProfileRepository implements OrgProfileRepository {
  const UnavailableOrgProfileRepository();

  static const _failure = ProfileFailure('firebase_unavailable');

  @override
  Future<OrgProfile> load() async => throw _failure;

  @override
  Future<AppUser> save(OrgProfile profile, {String? newPhone}) async =>
      throw _failure;

  @override
  Future<({String url, String publicId})> uploadLogo(XFile file) async =>
      throw _failure;
}
