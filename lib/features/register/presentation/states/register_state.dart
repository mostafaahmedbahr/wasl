import 'package:flutter/foundation.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';

enum RegisterStatus { idle, submitting, authenticated, failure }

enum RegisterStep { accountType, account, details, confirmation }

/// State for the three-step sign-up flow.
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

  bool get isSubmitting => status == RegisterStatus.submitting;
  bool get hasFailed => status == RegisterStatus.failure;
  bool get isAuthenticated =>
      status == RegisterStatus.authenticated && user != null;
  bool get isDonor => accountType == AccountType.donor;
  bool get isCharity => accountType == AccountType.charityOrg;
  bool get canContinue => accountType != null;

  static const int totalSteps = 4;

  int get stepNumber => step.index + 1;
  bool get isFirstStep => step == RegisterStep.accountType;
  bool get isDetailsStep => step == RegisterStep.details;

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
  }) {
    return RegisterState(
      step: step ?? this.step,
      accountType: clearAccountType ? null : accountType ?? this.accountType,
      status: status ?? this.status,
      user: clearUser ? null : user ?? this.user,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
      isSigningOut: isSigningOut ?? this.isSigningOut,
      organizationLogoUrl: organizationLogoUrl ?? this.organizationLogoUrl,
      organizationLogoPublicId:
          organizationLogoPublicId ?? this.organizationLogoPublicId,
      isUploadingImage: isUploadingImage ?? this.isUploadingImage,
    );
  }
}
