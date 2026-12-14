import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/auth/data/models/role_permissions.dart';

/// Authentication snapshot read from the trusted `users/{uid}` profile.
///
/// Roles and privileged claims are issued by the Admin SDK and are never
/// written or trusted by the client.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.accountType,
    this.status = 'active',
    this.governorate,
    this.area,
    this.phoneMasked,
    this.phoneLast4,
    this.donorInterests = const <String>[],
    this.showNameInDonations = true,
    this.dateOfBirth,
    this.gender,
    this.organizationNameAr,
    this.organizationNameEn,
    this.organizationContactEmail,
    this.organizationAddress,
    this.organizationStatus,
    this.organizationLogoUrl,
    this.staffOrgId,
    this.staffOrgName,
    this.staffRole,
    this.passwordTemporary = false,
  });

  final String uid;
  final String email;
  final String displayName;
  final AccountType accountType;
  final String status;
  final String? governorate;
  final String? area;
  final String? phoneMasked;
  final String? phoneLast4;
  final List<String> donorInterests;
  final bool showNameInDonations;
  final DateTime? dateOfBirth;
  final Gender? gender;

  // Charity-only profile, stored under the user's own document until a trusted
  // backend promotes it to the public `organizations` collection.
  final String? organizationNameAr;
  final String? organizationNameEn;
  final String? organizationContactEmail;
  final String? organizationAddress;
  final String? organizationStatus;
  final String? organizationLogoUrl;

  // Staff only (docs v1.9): the charity this account works for and its role
  // there, from `orgMemberships/{uid}`. [staffRole] is null once revoked.
  final String? staffOrgId;
  final String? staffOrgName;
  final OrgRole? staffRole;

  /// Set when the charity created the account; the staff member must pick
  /// their own password before using the app.
  final bool passwordTemporary;

  bool get isStaff => accountType == AccountType.charityStaff;

  /// The charity account itself or one of its staff: both see the charity
  /// screens, limited by [can].
  bool get worksForCharity => isCharity || (isStaff && staffRole != null);

  /// The organization this account acts for: its own uid for a charity.
  String? get orgId => isCharity ? uid : (isStaff ? staffOrgId : null);

  /// The charity's name as shown in the app.
  String? get orgDisplayName => isCharity
      ? (organizationNameAr ?? organizationNameEn ?? displayName)
      : staffOrgName;

  bool get mustChangePassword => isStaff && passwordTemporary;

  /// What this account may do for its charity. The charity account may do
  /// everything; staff what their role allows (RolePermissions). Firestore
  /// rules enforce the same matrix.
  Set<CasePermission> get permissions {
    if (isCharity) return {...CasePermission.values};
    final role = staffRole;
    if (isStaff && role != null) return RolePermissions.forRole(role);
    return const {};
  }

  bool can(CasePermission permission) => permissions.contains(permission);

  bool get isDonor => accountType == AccountType.donor;

  bool get isCharity => accountType == AccountType.charityOrg;

  bool get isAppAdmin => accountType == AccountType.appAdmin;

  /// Suspended accounts cannot sign in (set by the app admin).
  bool get isSuspended => status == 'suspended';

  bool get isCharityPending =>
      isCharity &&
      (organizationStatus == null || organizationStatus != 'approved');

  /// Copy with the fields the app admin can change, or the staff fields.
  AppUser copyWith({
    String? status,
    String? organizationStatus,
    String? staffOrgId,
    String? staffOrgName,
    OrgRole? staffRole,
    bool clearStaffRole = false,
    bool? passwordTemporary,
  }) => AppUser(
    uid: uid,
    email: email,
    displayName: displayName,
    accountType: accountType,
    status: status ?? this.status,
    governorate: governorate,
    area: area,
    phoneMasked: phoneMasked,
    phoneLast4: phoneLast4,
    donorInterests: donorInterests,
    showNameInDonations: showNameInDonations,
    dateOfBirth: dateOfBirth,
    gender: gender,
    organizationNameAr: organizationNameAr,
    organizationNameEn: organizationNameEn,
    organizationContactEmail: organizationContactEmail,
    organizationAddress: organizationAddress,
    organizationStatus: organizationStatus ?? this.organizationStatus,
    organizationLogoUrl: organizationLogoUrl,
    staffOrgId: staffOrgId ?? this.staffOrgId,
    staffOrgName: staffOrgName ?? this.staffOrgName,
    staffRole: clearStaffRole ? null : staffRole ?? this.staffRole,
    passwordTemporary: passwordTemporary ?? this.passwordTemporary,
  );

  factory AppUser.fromMap({
    required String uid,
    required Map<String, dynamic> data,
  }) {
    final organization = _asMap(data['organizationProfile']);
    final gender = GenderX.fromBackend(_asString(data['gender']));

    return AppUser(
      uid: uid,
      email: _asString(data['email']) ?? '',
      displayName: _asString(data['displayName']) ?? '',
      accountType:
          AccountTypeX.fromBackend(_asString(data['accountType'])) ??
          AccountType.donor,
      status: _asString(data['status']) ?? 'active',
      governorate: _asString(data['governorate']),
      area: _asString(data['area']),
      phoneMasked: _asString(data['phoneMasked']),
      phoneLast4: _asString(data['phoneLast4']),
      donorInterests:
          (data['donorInterests'] as List?)?.whereType<String>().toList(
            growable: false,
          ) ??
          const <String>[],
      showNameInDonations: data['showNameInDonations'] as bool? ?? true,
      dateOfBirth: _asDate(data['dob']),
      gender: gender,
      organizationNameAr: _asString(organization?['nameAr']),
      organizationNameEn: _asString(organization?['nameEn']),
      organizationContactEmail: _asString(organization?['contactEmail']),
      organizationAddress: _asString(organization?['addressDetails']),
      organizationStatus: _asString(organization?['status']),
      organizationLogoUrl: _asString(organization?['logoUrl']),
      staffOrgId: _asString(data['staffOrgId']),
      passwordTemporary: data['passwordTemporary'] == true,
    );
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static String? _asString(Object? value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return null;
  }

  static DateTime? _asDate(Object? value) {
    if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
    return null;
  }
}
