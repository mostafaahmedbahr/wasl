/// Intent-to-register payload collected from the sign-up flow.
///
/// This model never contains a raw phone number in any of its persisted forms:
/// only a masked value and the last four digits are written. Roles are never
/// part of this payload — they are issued by the Admin SDK (REG-5).
enum AccountType { donor, charityOrg }

extension AccountTypeX on AccountType {
  static AccountType? fromBackend(String? value) => switch (value) {
        'DONOR' => AccountType.donor,
        'CHARITY_ORG' => AccountType.charityOrg,
        _ => null,
      };

  String get backendValue => switch (this) {
        AccountType.donor => 'DONOR',
        AccountType.charityOrg => 'CHARITY_ORG',
      };
}

enum Gender { male, female }

extension GenderX on Gender {
  static Gender? fromBackend(String? value) => switch (value) {
        'MALE' => Gender.male,
        'FEMALE' => Gender.female,
        _ => null,
      };

  String get backendValue => switch (this) {
        Gender.male => 'MALE',
        Gender.female => 'FEMALE',
      };
}

class SignUpRequest {
  const SignUpRequest({
    required this.accountType,
    required this.displayName,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.governorate,
    required this.area,
    required this.phone,
    required this.termsAccepted,
    this.donorInterests = const <String>[],
    this.showNameInDonations = true,
    this.dateOfBirth,
    this.gender,
    this.organizationNameAr,
    this.organizationNameEn,
    this.organizationContactEmail,
    this.publicationNumber,
    this.organizationImageUrl,
    this.organizationImagePublicId,
    this.detailedAddress,
    this.latitude,
    this.longitude,
    this.websiteUrl,
    this.bankAccountNumber,
    this.bankId,
    this.bankName,
  });

  final AccountType accountType;
  final String displayName;
  final String email;
  final String password;
  final String confirmPassword;
  final String governorate;
  final String area;
  final String phone;
  final bool termsAccepted;
  final List<String> donorInterests;
  final bool showNameInDonations;
  final DateTime? dateOfBirth;
  final Gender? gender;

  final String? organizationNameAr;
  final String? organizationNameEn;
  final String? organizationContactEmail;
  final String? publicationNumber;
  final String? organizationImageUrl;
  final String? organizationImagePublicId;
  final String? detailedAddress;
  final double? latitude;
  final double? longitude;
  final String? websiteUrl;
  final String? bankAccountNumber;
  final String? bankId;
  final String? bankName;

  bool get isDonor => accountType == AccountType.donor;

  /// Firebase Auth token emails are compared verbatim by Firestore rules, so
  /// both the credential and the profile document must use the same form.
  String get normalizedEmail => email.trim().toLowerCase();

  /// Egyptian mobile numbers, with an optional country code stripped first.
  String get phoneDigits {
    var digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 13 && digits.startsWith('20')) {
      digits = digits.substring(2);
    }
    return digits;
  }

  String get phoneLast4 => phoneDigits.length >= 4
      ? phoneDigits.substring(phoneDigits.length - 4)
      : '';

  String get phoneMasked => '•••••••$phoneLast4';

  /// Fields shared by both account types, validated before leaving step 2.
  String? commonValidationError() {
    if (displayName.trim().isEmpty) return 'required_name';
    if (!email.trim().contains('@')) return 'invalid-email';
    if (password.length < 6) return 'weak-password';
    if (password != confirmPassword) return 'password_mismatch';
    if (governorate.trim().isEmpty) return 'required_governorate';
    if (area.trim().isEmpty) return 'required_area';
    if (phoneDigits.isEmpty) return 'required_phone';
    if (!RegExp(r'^01[0-25]\d{8}$').hasMatch(phoneDigits)) {
      return 'invalid_phone';
    }
    if (!termsAccepted) return 'terms_required';
    return null;
  }

  /// Validation for the charity identity/address step before moving on to the
  /// optional donation-details page.
  String? charityStepValidationError() {
    if ((organizationNameAr ?? '').trim().isEmpty) return 'required_org_name';
    if ((organizationImageUrl ?? '').trim().isEmpty) {
      return 'required_organization_image';
    }
    final hasAddress = (detailedAddress ?? '').trim().isNotEmpty;
    final hasCoordinates = latitude != null && longitude != null;
    if (!hasAddress && !hasCoordinates) return 'required_address_or_location';
    return null;
  }

  /// Final validation at submit time, including type-specific fields.
  String? validationError() {
    final common = commonValidationError();
    if (common != null) return common;

    if (isDonor) {
      if (dateOfBirth == null) return 'required_date_of_birth';
      if (dateOfBirth!.isAfter(DateTime.now())) return 'invalid_date_of_birth';
      if (gender == null) return 'required_gender';
      return null;
    }

    final charityStep = charityStepValidationError();
    if (charityStep != null) return charityStep;

    final website = (websiteUrl ?? '').trim();
    if (website.isNotEmpty) {
      final uri = Uri.tryParse(website);
      if (uri == null ||
          !uri.hasScheme ||
          (uri.scheme != 'http' && uri.scheme != 'https') ||
          uri.host.isEmpty) {
        return 'invalid_url';
      }
    }

    // Donation details are optional; if supplied, the values must still be
    // valid so donors never see a broken link or an unusable account number.
    final bankDigits = (bankAccountNumber ?? '').replaceAll(RegExp(r'\D'), '');
    if (bankDigits.isNotEmpty && bankDigits.length < 8) {
      return 'invalid_bank_account';
    }
    return null;
  }

  static String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toUserDocument({required String uid, required DateTime now}) {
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
    };
  }

  Map<String, dynamic> toOrganizationDocument({
    required String createdByUid,
    required DateTime now,
  }) {
    return <String, dynamic>{
      'nameAr': (organizationNameAr ?? '').trim(),
      'nameEn': (organizationNameEn ?? '').trim(),
      'status': 'pending',
      'governorate': governorate,
      'area': area,
      'phoneMasked': phoneMasked,
      'phoneLast4': phoneLast4,
      'publicationNumber': (publicationNumber ?? '').trim(),
      'logoUrl': organizationImageUrl,
      'logoPublicId': organizationImagePublicId,
      'addressDetails': (detailedAddress ?? '').trim(),
      if (latitude != null && longitude != null)
        'coordinates': <String, double>{'lat': latitude!, 'lng': longitude!},
      'locationSource':
          latitude != null && longitude != null ? 'device' : 'manual',
      'websiteUrl': (websiteUrl ?? '').trim(),
      'contactEmail': (organizationContactEmail ?? '').trim(),
      'bankAccountNumber': (bankAccountNumber ?? '').trim(),
      'bankId': bankId,
      'bankName': (bankName ?? '').trim(),
      'createdByUid': createdByUid,
      'createdAt': now.toIso8601String(),
    };
  }

  /// Single `users/{uid}` document written at sign-up. Charity details are
  /// nested under the user's own document so they stay inside the client
  /// write granted by `firestore.rules`; a trusted Cloud Function can later
  /// promote them to the public `organizations` collection after review.
  Map<String, dynamic> toRegistrationDocument({
    required String uid,
    required DateTime now,
  }) {
    return <String, dynamic>{
      ...toUserDocument(uid: uid, now: now),
      if (!isDonor)
        'organizationProfile': toOrganizationDocument(
          createdByUid: uid,
          now: now,
        ),
    };
  }
}
