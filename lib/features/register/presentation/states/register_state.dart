import '../../../login/data/models/sign_up_request.dart';

enum RegisterStep { accountType, details, charityDetails, charityDonationDetails }

enum RegisterStatus { initial, loading, uploadingImage, success, failure }

class RegisterState {
  const RegisterState({
    this.step = RegisterStep.accountType,
    this.status = RegisterStatus.initial,
    this.accountType,
    this.errorCode,
    this.obscurePassword = true,
    this.obscureConfirmPassword = true,
    this.selectedInterests = const <String>[],
    this.showNameInDonations = true,
    this.termsAccepted = false,
    this.dateOfBirth,
    this.gender,
    this.organizationImageUrl,
    this.organizationImagePublicId,
  });

  final RegisterStep step;
  final RegisterStatus status;
  final AccountType? accountType;
  final String? errorCode;
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final List<String> selectedInterests;
  final bool showNameInDonations;
  final bool termsAccepted;
  final DateTime? dateOfBirth;
  final Gender? gender;
  final String? organizationImageUrl;
  final String? organizationImagePublicId;

  bool get isLoading =>
      status == RegisterStatus.loading ||
      status == RegisterStatus.uploadingImage;
  bool get isDonor => accountType == AccountType.donor;
  bool get isCharity => accountType == AccountType.charityOrg;

  factory RegisterState.initial() => const RegisterState();

  RegisterState copyWith({
    RegisterStep? step,
    RegisterStatus? status,
    AccountType? accountType,
    bool clearAccountType = false,
    String? errorCode,
    bool clearError = false,
    bool? obscurePassword,
    bool? obscureConfirmPassword,
    List<String>? selectedInterests,
    bool? showNameInDonations,
    bool? termsAccepted,
    DateTime? dateOfBirth,
    bool clearDateOfBirth = false,
    Gender? gender,
    bool clearGender = false,
    String? organizationImageUrl,
    bool clearOrganizationImage = false,
    String? organizationImagePublicId,
  }) {
    return RegisterState(
      step: step ?? this.step,
      status: status ?? this.status,
      accountType: clearAccountType ? null : (accountType ?? this.accountType),
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
      obscurePassword: obscurePassword ?? this.obscurePassword,
      obscureConfirmPassword:
          obscureConfirmPassword ?? this.obscureConfirmPassword,
      selectedInterests: selectedInterests ?? this.selectedInterests,
      showNameInDonations:
          showNameInDonations ?? this.showNameInDonations,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      dateOfBirth:
          clearDateOfBirth ? null : (dateOfBirth ?? this.dateOfBirth),
      gender: clearGender ? null : (gender ?? this.gender),
      organizationImageUrl: clearOrganizationImage
          ? null
          : (organizationImageUrl ?? this.organizationImageUrl),
      organizationImagePublicId: clearOrganizationImage
          ? null
          : (organizationImagePublicId ?? this.organizationImagePublicId),
    );
  }
}
