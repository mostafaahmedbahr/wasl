import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/admin/data/models/admin_enums.dart';
import 'package:wasl/features/admin/data/models/platform_stats.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableAdminRepository implements AdminRepository {
  const UnavailableAdminRepository();

  static const _failure = AdminFailure('firebase_unavailable');

  @override
  Future<List<AppUser>> charities() async => throw _failure;

  @override
  Future<void> setCharityStatus(String uid, CharityReviewStatus status) async =>
      throw _failure;

  @override
  Future<List<HouseholdCase>> allCases({int limit = 100}) async =>
      throw _failure;

  @override
  Future<List<AppUser>> users() async => throw _failure;

  @override
  Future<void> setAccountStatus(String uid, AccountStatus status) async =>
      throw _failure;

  @override
  Future<PlatformStats> platformStats() async => throw _failure;
}
