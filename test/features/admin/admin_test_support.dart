import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/admin/data/models/admin_enums.dart';
import 'package:wasl/features/admin/data/models/platform_stats.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';

/// In-memory [AdminRepository] that records every change it is asked for.
class FakeAdminRepository implements AdminRepository {
  FakeAdminRepository({
    List<AppUser>? accounts,
    this.cases = const <HouseholdCase>[],
    this.loadError,
    this.updateError,
    this.stats,
  }) : accounts = accounts ?? sampleUsers();

  List<AppUser> accounts;
  List<HouseholdCase> cases;
  AdminFailure? loadError;
  AdminFailure? updateError;
  PlatformStats? stats;
  int statsLoads = 0;

  final List<(String, CharityReviewStatus)> charityChanges = [];
  final List<(String, AccountStatus)> statusChanges = [];

  @override
  Future<List<AppUser>> charities() async {
    if (loadError != null) throw loadError!;
    return accounts.where((user) => user.isCharity).toList();
  }

  @override
  Future<void> setCharityStatus(String uid, CharityReviewStatus status) async {
    if (updateError != null) throw updateError!;
    charityChanges.add((uid, status));
  }

  @override
  Future<List<HouseholdCase>> allCases({int limit = 100}) async {
    if (loadError != null) throw loadError!;
    return cases;
  }

  @override
  Future<List<AppUser>> users() async {
    if (loadError != null) throw loadError!;
    return accounts;
  }

  @override
  Future<void> setAccountStatus(String uid, AccountStatus status) async {
    if (updateError != null) throw updateError!;
    statusChanges.add((uid, status));
  }

  @override
  Future<PlatformStats> platformStats() async {
    statsLoads++;
    if (loadError != null) throw loadError!;
    return stats ?? sampleStats();
  }
}

PlatformStats sampleStats({int openReports = 2, ReviewTime? reviewTime}) =>
    PlatformStats(
      charities: 10,
      charitiesApproved: 6,
      charitiesRejected: 1,
      charitiesSuspended: 1,
      donors: 120,
      staff: 14,
      cases: 75,
      casesCompleted: 20,
      casesPublished: 30,
      donationsConfirmed: 40,
      donationsConfirmedAmount: 125000,
      donationsPending: 5,
      donationsRejected: 3,
      inKindOpen: 7,
      inKindReceived: 9,
      openReports: openReports,
      reviewTime: reviewTime,
    );

List<AppUser> sampleUsers() => const [
  AppUser(
    uid: 'charity-pending',
    email: 'khair@example.com',
    displayName: 'سارة',
    accountType: AccountType.charityOrg,
    organizationNameAr: 'جمعية الخير',
    organizationStatus: 'pending',
  ),
  AppUser(
    uid: 'charity-approved',
    email: 'amal@example.com',
    displayName: 'منى',
    accountType: AccountType.charityOrg,
    organizationNameAr: 'جمعية الأمل',
    organizationStatus: 'approved',
  ),
  AppUser(
    uid: 'donor-1',
    email: 'ahmed@example.com',
    displayName: 'أحمد علي',
    accountType: AccountType.donor,
  ),
  AppUser(
    uid: 'donor-suspended',
    email: 'omar@example.com',
    displayName: 'عمر حسن',
    accountType: AccountType.donor,
    status: 'suspended',
  ),
  AppUser(
    uid: 'admin-1',
    email: 'admin@example.com',
    displayName: 'مدير',
    accountType: AccountType.appAdmin,
  ),
];

HouseholdCase sampleCase({
  required String id,
  required String code,
  required String name,
  required String ownerOrgId,
}) {
  return HouseholdCase.fromMap(id, <String, dynamic>{
    'caseCode': code,
    'ownerOrgId': ownerOrgId,
    'status': 'new',
    'fullName': name,
    'address': <String, dynamic>{'governorate': 'cairo', 'area': 'nasr_city'},
    'createdAt': '2026-12-01T10:00:00.000',
  });
}
