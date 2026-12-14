import 'package:flutter/foundation.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';

enum RegisterStatus { idle, submitting, authenticated, failure }

enum RegisterStep { accountType, account, details, confirmation }

/// Steps each account type walks through, in order. The single source of
/// truth for navigation, the stepper rail and "step N of M".
///
/// Donors finish at [RegisterStep.details]; charity organizers continue into
/// [RegisterStep.confirmation]. Before a type is picked only the shared
/// steps are known, so the donor path is shown.
List<RegisterStep> registerStepsFor(AccountType? type) => switch (type) {
  AccountType.charityOrg => const [
    RegisterStep.accountType,
    RegisterStep.account,
    RegisterStep.details,
    RegisterStep.confirmation,
  ],
  // The app admin and staff never sign up in the app; they fall back to the
  // donor path.
  AccountType.donor ||
  AccountType.appAdmin ||
  AccountType.charityStaff ||
  null => const [
    RegisterStep.accountType,
    RegisterStep.account,
    RegisterStep.details,
  ],
};

/// State for the sign-up flow (3 steps for donors, 4 for charities).
@immutable
class RegisterState {
  const RegisterState({
    this.step = RegisterStep.accountType,
    this.accountType,
    this.status = RegisterStatus.idle,
    this.user,
    this.errorCode,
    this.isSigningOut = false,
    this.organizationLogoUrl,
    this.organizationLogoPublicId,
    this.isUploadingImage = false,
    this.logoErrorCode,
  });

  final RegisterStep step;
  final AccountType? accountType;
  final RegisterStatus status;
  final AppUser? user;
  final String? errorCode;
  final bool isSigningOut;
  final String? organizationLogoUrl;
  final String? organizationLogoPublicId;
  final bool isUploadingImage;

  /// Logo pick/upload failure, shown inline under the logo picker. Kept apart
  /// from [errorCode] because the logo is optional and never blocks sign-up.
  final String? logoErrorCode;

  bool get hasLogo =>
      organizationLogoUrl != null && organizationLogoUrl!.isNotEmpty;

  bool get isSubmitting => status == RegisterStatus.submitting;
  bool get hasFailed => status == RegisterStatus.failure;
  bool get isAuthenticated =>
      status == RegisterStatus.authenticated && user != null;
  bool get isDonor => accountType == AccountType.donor;
  bool get isCharity => accountType == AccountType.charityOrg;
  bool get canContinue => accountType != null;

  /// The steps for the selected account type.
  List<RegisterStep> get steps => registerStepsFor(accountType);
  int get totalSteps => steps.length;
  int get stepIndex => steps.indexOf(step);
  int get stepNumber => stepIndex + 1;
  bool get isFirstStep => step == steps.first;
  bool get isLastStep => step == steps.last;
  bool get isDetailsStep => step == RegisterStep.details;

  /// The step after [step] for this account type, or null on the last one.
  RegisterStep? get nextStep =>
      isLastStep || stepIndex < 0 ? null : steps[stepIndex + 1];

  /// The step before [step], or null on the first one.
  RegisterStep? get previousStep =>
      stepIndex <= 0 ? null : steps[stepIndex - 1];

  RegisterState copyWith({
    RegisterStep? step,
    AccountType? accountType,
    RegisterStatus? status,
    AppUser? user,
    String? errorCode,
    bool clearError = false,
    bool clearAccountType = false,
    bool clearUser = false,
    bool? isSigningOut,
    String? organizationLogoUrl,
    String? organizationLogoPublicId,
    bool? isUploadingImage,
    String? logoErrorCode,
    bool clearLogoError = false,
    bool clearLogo = false,
  }) {
    return RegisterState(
      step: step ?? this.step,
      accountType: clearAccountType ? null : accountType ?? this.accountType,
      status: status ?? this.status,
      user: clearUser ? null : user ?? this.user,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
      isSigningOut: isSigningOut ?? this.isSigningOut,
      organizationLogoUrl: clearLogo
          ? null
          : organizationLogoUrl ?? this.organizationLogoUrl,
      organizationLogoPublicId: clearLogo
          ? null
          : organizationLogoPublicId ?? this.organizationLogoPublicId,
      isUploadingImage: isUploadingImage ?? this.isUploadingImage,
      logoErrorCode: clearLogoError
          ? null
          : logoErrorCode ?? this.logoErrorCode,
    );
  }
}
