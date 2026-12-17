import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/features/admin/data/models/admin_enums.dart';
import 'package:wasl/features/admin/data/models/platform_stats.dart';

/// Data contract for the app-admin screens. Every call is re-checked by the
/// Firestore rules (`isAppAdmin`); failures are [AdminFailure]s.
abstract interface class AdminRepository {
  /// Every charity account (`accountType == CHARITY_ORG`).
  Future<List<AppUser>> charities();

  /// Sets a charity's `organizationProfile.status`.
  Future<void> setCharityStatus(String uid, CharityReviewStatus status);

  /// The most recent cases across all charities, newest first.
  Future<List<HouseholdCase>> allCases({int limit = 100});

  /// Every account, admins included (they are shown but not editable).
  Future<List<AppUser>> users();

  /// Suspends or reactivates an account.
  Future<void> setAccountStatus(String uid, AccountStatus status);

  /// Platform-wide figures for the overview tab (docs v1.11, ADM-1/2).
  Future<PlatformStats> platformStats();
}
