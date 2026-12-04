import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/features/org_profile/data/models/org_profile.dart';

/// Reads and saves the signed-in charity's own profile.
abstract interface class OrgProfileRepository {
  /// Throws `ProfileFailure`.
  Future<OrgProfile> load();

  /// Saves [profile] and copies the public name, logo and bank details onto
  /// the charity's open published cases in the same write, so donors never
  /// see stale payment details. Returns the refreshed signed-in user.
  Future<AppUser> save(OrgProfile profile, {String? newPhone});

  /// Uploads a new logo and returns its `(url, publicId)`.
  Future<({String url, String publicId})> uploadLogo(XFile file);
}
