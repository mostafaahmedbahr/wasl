import 'package:flutter/widgets.dart';

import 'package:wasl/core/auth/data/auth_validators.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/features/register/data/models/registration_draft.dart';

/// Controllers and selections for the sign-up form.
///
/// Kept in the screen state so values survive moving between the type and
/// details steps. It is presentation-only and never persisted directly.
class RegisterFormData {
  final TextEditingController displayName = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController confirmPassword = TextEditingController();
  final TextEditingController dateOfBirthText = TextEditingController();
  final TextEditingController organizationNameAr = TextEditingController();
  final TextEditingController organizationNameEn = TextEditingController();
  final TextEditingController organizationContactEmail =
      TextEditingController();
  final TextEditingController organizationAddress = TextEditingController();
  final TextEditingController organizationWebsiteUrl = TextEditingController();
  final TextEditingController organizationBankAccountNumber =
      TextEditingController();

  String? governorate;
  String? area;
  DateTime? dateOfBirth;
  Gender? gender;
  String? organizationBankId;
  double? organizationLatitude;
  double? organizationLongitude;
  bool organizationIsActive = true;
  final Set<String> interests = <String>{};
  bool showNameInDonations = true;
  bool termsAccepted = false;

  bool get hasLocation =>
      organizationLatitude != null && organizationLongitude != null;

  RegistrationDraft toDraft(
    AccountType type, {
    bool isArabic = true,
    String? organizationLogoUrl,
    String? organizationLogoPublicId,
  }) {
    final isDonor = type == AccountType.donor;

    return RegistrationDraft(
      accountType: type,
      displayName: displayName.text,
      email: email.text,
      password: password.text,
      confirmPassword: confirmPassword.text,
      phone: phone.text,
      governorate: governorate ?? '',
      area: area ?? '',
      termsAccepted: termsAccepted,
      dateOfBirth: isDonor ? dateOfBirth : null,
      gender: isDonor ? gender : null,
      donorInterests: isDonor
          ? interests.toList(growable: false)
          : const <String>[],
      showNameInDonations: showNameInDonations,
      organizationNameAr: isDonor ? null : organizationNameAr.text,
      organizationNameEn: isDonor ? null : organizationNameEn.text,
      organizationContactEmail: isDonor ? null : organizationContactEmail.text,
      organizationAddress: isDonor ? null : organizationAddress.text,
      organizationLogoUrl: isDonor ? null : organizationLogoUrl,
      organizationLogoPublicId: isDonor ? null : organizationLogoPublicId,
      organizationWebsiteUrl: isDonor ? null : organizationWebsiteUrl.text,
      organizationBankId: isDonor ? null : organizationBankId,
      organizationBankName: isDonor
          ? null
          : RegistrationCatalog.bankLabel(organizationBankId, isArabic),
      organizationBankAccountNumber: isDonor
          ? null
          : normalizeBankAccountNumber(organizationBankAccountNumber.text),
      organizationLatitude: isDonor ? null : organizationLatitude,
      organizationLongitude: isDonor ? null : organizationLongitude,
      organizationIsActive: organizationIsActive,
    );
  }

  void clearPasswords() {
    password.clear();
    confirmPassword.clear();
  }

  void reset() {
    displayName.clear();
    email.clear();
    phone.clear();
    password.clear();
    confirmPassword.clear();
    dateOfBirthText.clear();
    organizationNameAr.clear();
    organizationNameEn.clear();
    organizationContactEmail.clear();
    organizationAddress.clear();
    organizationWebsiteUrl.clear();
    organizationBankAccountNumber.clear();
    governorate = null;
    area = null;
    dateOfBirth = null;
    gender = null;
    organizationBankId = null;
    organizationLatitude = null;
    organizationLongitude = null;
    organizationIsActive = true;
    interests.clear();
    showNameInDonations = true;
    termsAccepted = false;
  }

  void dispose() {
    displayName.dispose();
    email.dispose();
    phone.dispose();
    password.dispose();
    confirmPassword.dispose();
    dateOfBirthText.dispose();
    organizationNameAr.dispose();
    organizationNameEn.dispose();
    organizationContactEmail.dispose();
    organizationAddress.dispose();
    organizationWebsiteUrl.dispose();
    organizationBankAccountNumber.dispose();
  }
}
