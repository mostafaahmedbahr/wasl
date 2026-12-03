import 'package:flutter/widgets.dart';

import 'package:wasl/core/validators/input_validators.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/features/register/data/models/registration_draft.dart';
import 'package:wasl/features/register/presentation/states/register_form_state.dart';

/// Text controllers for the sign-up form.
///
/// Kept in the screen state so values survive moving between steps. Choices
/// (dropdowns, chips, switches) live in `RegisterFormCubit`; [toDraft] merges
/// both. It is presentation-only and never persisted directly.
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

  RegistrationDraft toDraft(
    AccountType type,
    RegisterFormState selections, {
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
      governorate: selections.governorate ?? '',
      area: selections.area ?? '',
      termsAccepted: selections.termsAccepted,
      dateOfBirth: isDonor ? selections.dateOfBirth : null,
      gender: isDonor ? selections.gender : null,
      donorInterests: isDonor
          ? selections.interests.toList(growable: false)
          : const <String>[],
      showNameInDonations: selections.showNameInDonations,
      organizationNameAr: isDonor ? null : organizationNameAr.text,
      organizationNameEn: isDonor ? null : organizationNameEn.text,
      organizationContactEmail: isDonor ? null : organizationContactEmail.text,
      organizationAddress: isDonor ? null : organizationAddress.text,
      organizationLogoUrl: isDonor ? null : organizationLogoUrl,
      organizationLogoPublicId: isDonor ? null : organizationLogoPublicId,
      organizationWebsiteUrl: isDonor ? null : organizationWebsiteUrl.text,
      organizationBankId: isDonor ? null : selections.bankId,
      organizationBankName: isDonor
          ? null
          : RegistrationCatalog.bankLabel(selections.bankId, isArabic),
      organizationBankAccountNumber: isDonor
          ? null
          : normalizeBankAccountNumber(organizationBankAccountNumber.text),
      organizationLatitude: isDonor ? null : selections.latitude,
      organizationLongitude: isDonor ? null : selections.longitude,
      organizationIsActive: selections.isActive,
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
