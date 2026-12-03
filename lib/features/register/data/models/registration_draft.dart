import 'package:wasl/core/validators/egypt_validators.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';

/// Payload collected by the sign-up flow and written to Firebase.
///
/// The raw phone number and password never leave this object's transients:
/// only a masked phone, the last four digits and the Auth credential are
/// persisted. Roles are never part of the payload (issued by the Admin SDK).
class RegistrationDraft {
  const RegistrationDraft({
    required this.accountType,
    required this.displayName,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.phone,
    required this.governorate,
    required this.area,
    required this.termsAccepted,
    this.dateOfBirth,
    this.gender,
    this.donorInterests = const <String>[],
    this.showNameInDonations = true,
    this.organizationNameAr,
    this.organizationNameEn,
    this.organizationContactEmail,
    this.organizationAddress,
    this.organizationLogoUrl,
    this.organizationLogoPublicId,
    this.organizationWebsiteUrl,
    this.organizationBankId,
    this.organizationBankName,
    this.organizationBankAccountNumber,
    this.organizationLatitude,
    this.organizationLongitude,
    this.organizationIsActive = true,
  });

  final AccountType accountType;
  final String displayName;
  final String email;
  final String password;
  final String confirmPassword;
  final String phone;
  final String governorate;
  final String area;
  final bool termsAccepted;

  final DateTime? dateOfBirth;
  final Gender? gender;
  final List<String> donorInterests;
  final bool showNameInDonations;

  final String? organizationNameAr;
  final String? organizationNameEn;
  final String? organizationContactEmail;
  final String? organizationAddress;
  final String? organizationLogoUrl;
  final String? organizationLogoPublicId;
  final String? organizationWebsiteUrl;
  final String? organizationBankId;
  final String? organizationBankName;
  final String? organizationBankAccountNumber;
  final double? organizationLatitude;
  final double? organizationLongitude;
  final bool organizationIsActive;

  bool get hasCoordinates =>
      organizationLatitude != null && organizationLongitude != null;

  bool get isDonor => accountType == AccountType.donor;

  bool get isCharity => accountType == AccountType.charityOrg;

  /// Firebase Auth compares the token email verbatim with the Firestore rule,
  /// so both writes use the same normalized form.
  String get normalizedEmail => email.trim().toLowerCase();

  /// Egyptian mobile number normalized to `01XXXXXXXXX`.
  String get phoneDigits => normalizeEgyptianPhone(phone);

  String get phoneLast4 => phoneDigits.length >= 4
      ? phoneDigits.substring(phoneDigits.length - 4)
      : '';

  String get phoneMasked => '•••••••$phoneLast4';

  /// Single `users/{uid}` document. Every top-level key is allowed by the
  /// restricted `create` rule; privileged fields are never sent.
  Map<String, dynamic> toUserDocument({required DateTime now}) {
    return <String, dynamic>{
      'accountType': accountType.backendValue,
      'displayName': displayName.trim(),
      'email': normalizedEmail,
      'status': 'active',
      'governorate': governorate,
      'area': area,
      'phoneMasked': phoneMasked,
      'phoneLast4': phoneLast4,
      if (isDonor) ...<String, dynamic>{
        'donorInterests': donorInterests,
        'showNameInDonations': showNameInDonations,
        'dob': dateOfBirth == null ? null : _dateOnly(dateOfBirth!),
        'gender': gender?.backendValue,
      },
      'termsAcceptedAt': now.toIso8601String(),
      'createdAt': now.toIso8601String(),
      if (!isDonor)
        'organizationProfile': <String, dynamic>{
          'nameAr': organizationNameAr?.trim() ?? '',
          'nameEn': organizationNameEn?.trim() ?? '',
          'contactEmail': organizationContactEmail?.trim() ?? '',
          'addressDetails': organizationAddress?.trim() ?? '',
          'logoUrl': organizationLogoUrl,
          'logoPublicId': organizationLogoPublicId,
          'websiteUrl': organizationWebsiteUrl?.trim() ?? '',
          'bankId': organizationBankId,
          'bankName': organizationBankName?.trim() ?? '',
          'bankAccountNumber': organizationBankAccountNumber?.trim() ?? '',
          if (hasCoordinates)
            'coordinates': <String, double>{
              'lat': organizationLatitude!,
              'lng': organizationLongitude!,
            },
          'locationSource': hasCoordinates ? 'device' : 'manual',
          'isActive': organizationIsActive,
          'status': 'pending',
          'createdAt': now.toIso8601String(),
        },
    };
  }

  static String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
