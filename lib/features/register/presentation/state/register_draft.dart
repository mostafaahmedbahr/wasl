import 'package:flutter/widgets.dart';

import '../../../login/data/models/sign_up_request.dart';
import '../../data/registration_catalog.dart';
import '../states/register_state.dart';

/// Holds text controllers for the whole flow so values survive step changes.
class RegisterDraft {
  final displayName = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  final phone = TextEditingController();
  final dateOfBirth = TextEditingController();

  String governorateId = '';
  String? areaId;

  final organizationNameAr = TextEditingController();
  final organizationNameEn = TextEditingController();
  final organizationContactEmail = TextEditingController();
  final publicationNumber = TextEditingController();
  final detailedAddress = TextEditingController();
  final websiteUrl = TextEditingController();
  final bankAccountNumber = TextEditingController();
  String? bankId;

  double? latitude;
  double? longitude;

  void setLocation(double lat, double lng) {
    latitude = lat;
    longitude = lng;
  }

  void clearLocation() {
    latitude = null;
    longitude = null;
  }

  /// Builds the final payload from every step. Only fields belonging to the
  /// selected account type are included (REG-6).
  SignUpRequest toRequest(RegisterState state, {required bool isArabic}) {
    final isDonor = state.isDonor;
    return SignUpRequest(
      accountType: state.accountType ?? AccountType.donor,
      displayName: displayName.text,
      email: email.text,
      password: password.text,
      confirmPassword: confirmPassword.text,
      governorate: governorateId,
      area: areaId ?? '',
      phone: phone.text,
      termsAccepted: state.termsAccepted,
      donorInterests: isDonor ? List<String>.from(state.selectedInterests) : const [],
      showNameInDonations: state.showNameInDonations,
      dateOfBirth: isDonor ? state.dateOfBirth : null,
      gender: isDonor ? state.gender : null,
      organizationNameAr: isDonor ? null : organizationNameAr.text,
      organizationNameEn: isDonor ? null : organizationNameEn.text,
      organizationContactEmail: isDonor ? null : organizationContactEmail.text,
      publicationNumber: isDonor ? null : publicationNumber.text,
      organizationImageUrl: isDonor ? null : state.organizationImageUrl,
      organizationImagePublicId: isDonor ? null : state.organizationImagePublicId,
      detailedAddress: isDonor ? null : detailedAddress.text,
      latitude: isDonor ? null : latitude,
      longitude: isDonor ? null : longitude,
      websiteUrl: isDonor ? null : websiteUrl.text,
      bankAccountNumber: isDonor ? null : bankAccountNumber.text,
      bankId: isDonor ? null : bankId,
      bankName: isDonor
          ? null
          : RegistrationCatalog.labelFor(
              RegistrationCatalog.banks,
              bankId,
              isArabic,
            ),
    );
  }

  void dispose() {
    displayName.dispose();
    email.dispose();
    password.dispose();
    confirmPassword.dispose();
    phone.dispose();
    dateOfBirth.dispose();
    organizationNameAr.dispose();
    organizationNameEn.dispose();
    organizationContactEmail.dispose();
    publicationNumber.dispose();
    detailedAddress.dispose();
    websiteUrl.dispose();
    bankAccountNumber.dispose();
  }
}
