import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/validators/egypt_validators.dart';

/// Everything a charity account may change about itself: its account name,
/// region, phone and the public `organizationProfile` (logo, names, about,
/// contact, address and bank details).
///
/// Review fields (`status`, `reviewedAt`, `reviewedByUid`), `isActive`,
/// `createdAt`, `email` and `accountType` are read-only here and in the
/// rules (`isAllowedCharitySelfUpdate`).
class OrgProfile {
  const OrgProfile({
    required this.displayName,
    required this.nameAr,
    this.nameEn = '',
    this.about = '',
    this.contactEmail = '',
    this.contactPhone = '',
    this.websiteUrl = '',
    this.addressDetails = '',
    this.governorate,
    this.area,
    this.latitude,
    this.longitude,
    this.logoUrl,
    this.logoPublicId,
    this.bankId,
    this.bankAccountNumber = '',
    this.phoneMasked,
    this.status,
  });

  final String displayName;
  final String nameAr;
  final String nameEn;
  final String about;
  final String contactEmail;

  /// Public number donors call (in-kind claims, INK-10). Unlike the
  /// account phone (REG-3) it is stored in full, because the charity
  /// publishes it on purpose.
  final String contactPhone;
  final String websiteUrl;
  final String addressDetails;
  final String? governorate;
  final String? area;
  final double? latitude;
  final double? longitude;
  final String? logoUrl;
  final String? logoPublicId;
  final String? bankId;
  final String bankAccountNumber;

  /// Read-only: the raw phone is never stored (REG-3).
  final String? phoneMasked;

  /// Read-only review status (`pending` / `approved` / `rejected`).
  final String? status;

  static const int aboutMaxLength = 600;

  bool get isApproved => status == 'approved';

  bool get hasCoordinates => latitude != null && longitude != null;

  /// Name donors see on published cases.
  String get publicName => nameAr.isNotEmpty ? nameAr : displayName;

  factory OrgProfile.fromUserDocument(Map<String, dynamic> data) {
    final raw = data['organizationProfile'];
    final org = raw is Map
        ? Map<String, dynamic>.from(raw)
        : const <String, dynamic>{};
    final coordinates = org['coordinates'];

    return OrgProfile(
      displayName: _text(data['displayName']),
      nameAr: _text(org['nameAr']),
      nameEn: _text(org['nameEn']),
      about: _text(org['about']),
      contactEmail: _text(org['contactEmail']),
      contactPhone: _text(org['contactPhone']),
      websiteUrl: _text(org['websiteUrl']),
      addressDetails: _text(org['addressDetails']),
      governorate: _optional(data['governorate']),
      area: _optional(data['area']),
      latitude: coordinates is Map ? _double(coordinates['lat']) : null,
      longitude: coordinates is Map ? _double(coordinates['lng']) : null,
      logoUrl: _optional(org['logoUrl']),
      logoPublicId: _optional(org['logoPublicId']),
      bankId: _optional(org['bankId']),
      bankAccountNumber: _text(org['bankAccountNumber']),
      phoneMasked: _optional(data['phoneMasked']),
      status: _optional(org['status']),
    );
  }

  OrgProfile copyWith({
    String? logoUrl,
    String? logoPublicId,
    bool clearLogo = false,
  }) {
    return OrgProfile(
      displayName: displayName,
      nameAr: nameAr,
      nameEn: nameEn,
      about: about,
      contactEmail: contactEmail,
      contactPhone: contactPhone,
      websiteUrl: websiteUrl,
      addressDetails: addressDetails,
      governorate: governorate,
      area: area,
      latitude: latitude,
      longitude: longitude,
      logoUrl: clearLogo ? null : logoUrl ?? this.logoUrl,
      logoPublicId: clearLogo ? null : logoPublicId ?? this.logoPublicId,
      bankId: bankId,
      bankAccountNumber: bankAccountNumber,
      phoneMasked: phoneMasked,
      status: status,
    );
  }

  /// Field-path update for `users/{uid}`. Dotted paths keep the review
  /// fields of `organizationProfile` untouched. [newPhone] replaces the
  /// masked phone when the charity typed a new number.
  Map<String, Object?> toUserUpdate({String? newPhone}) {
    final phone = newPhone == null ? '' : normalizeEgyptianPhone(newPhone);
    final last4 = phone.length >= 4 ? phone.substring(phone.length - 4) : '';

    return <String, Object?>{
      'displayName': displayName.trim(),
      'governorate': governorate,
      'area': area,
      if (last4.isNotEmpty) ...{
        'phoneMasked': '•••••••$last4',
        'phoneLast4': last4,
      },
      'organizationProfile.nameAr': nameAr.trim(),
      'organizationProfile.nameEn': nameEn.trim(),
      'organizationProfile.about': about.trim(),
      'organizationProfile.contactEmail': contactEmail.trim(),
      'organizationProfile.contactPhone': contactPhone.trim().isEmpty
          ? ''
          : normalizeEgyptianPhone(contactPhone),
      'organizationProfile.websiteUrl': websiteUrl.trim(),
      'organizationProfile.addressDetails': addressDetails.trim(),
      'organizationProfile.logoUrl': logoUrl,
      'organizationProfile.logoPublicId': logoPublicId,
      'organizationProfile.bankId': bankId,
      'organizationProfile.bankName': bankId == null
          ? ''
          : RegistrationCatalog.bankLabel(bankId, true),
      'organizationProfile.bankAccountNumber': bankAccountNumber.trim(),
      'organizationProfile.coordinates': hasCoordinates
          ? <String, double>{'lat': latitude!, 'lng': longitude!}
          : null,
      'organizationProfile.locationSource': hasCoordinates
          ? 'device'
          : 'manual',
    };
  }

  static String _text(Object? value) => value is String ? value.trim() : '';

  static String? _optional(Object? value) {
    final text = _text(value);
    return text.isEmpty ? null : text;
  }

  static double? _double(Object? value) =>
      value is num ? value.toDouble() : null;
}
