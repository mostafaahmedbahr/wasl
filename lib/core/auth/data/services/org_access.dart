import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/role_permissions.dart';

/// What the signed-in account may do for its charity, for screens that are
/// pushed above the shell and do not receive the user (docs v1.9).
///
/// The shell sets it from [AppUser.permissions] on sign-in. Until then, and
/// for the charity account itself, everything is allowed: the Firestore
/// rules are the real check, this only hides what would be refused.
abstract final class OrgAccess {
  static Set<CasePermission> _permissions = {...CasePermission.values};

  static bool can(CasePermission permission) =>
      _permissions.contains(permission);

  static void adopt(AppUser user) {
    _permissions = user.worksForCharity
        ? user.permissions
        : {...CasePermission.values};
  }

  static void reset() => _permissions = {...CasePermission.values};
}
