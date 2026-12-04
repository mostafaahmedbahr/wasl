import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/admin/data/models/admin_enums.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';

/// In-memory [AdminRepository] that records every change it is asked for.
class FakeAdminRepository implements AdminRepository {
  FakeAdminRepository({
    List<AppUser>? accounts,
    this.cases = const <HouseholdCase>[],
    this.loadError,
    this.updateError,
  }) : accounts = accounts ?? sampleUsers();

  List<AppUser> accounts;
  List<HouseholdCase> cases;
  AdminFailure? loadError;
  AdminFailure? updateError;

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
}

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
