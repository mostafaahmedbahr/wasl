import 'package:flutter/foundation.dart';

import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/validators/password_policy.dart';

/// Non-text selections of the sign-up form (dropdowns, chips, switches).
///
/// Text input stays in `RegisterFormData` controllers; everything the user
/// picks lives here so widgets rebuild through `RegisterFormCubit` instead of
/// `setState`.
@immutable
class RegisterFormState {
  const RegisterFormState({
    this.governorate,
    this.area,
    this.dateOfBirth,
    this.gender,
    this.bankId,
    this.latitude,
    this.longitude,
    this.isActive = true,
    this.interests = const <String>{},
    this.showNameInDonations = true,
    this.termsAccepted = false,
    this.password = '',
  });

  final String? governorate;
  final String? area;
  final DateTime? dateOfBirth;
  final Gender? gender;
  final String? bankId;
  final double? latitude;
  final double? longitude;
  final bool isActive;
  final Set<String> interests;
  final bool showNameInDonations;
  final bool termsAccepted;

  /// Mirrors the password field so the live requirement checklist rebuilds.
  final String password;

  bool get hasLocation => latitude != null && longitude != null;

  /// Live result of the password policy for the checklist under the field.
  PasswordCheck get passwordCheck => PasswordCheck(password);

  RegisterFormState copyWith({
    String? governorate,
    String? area,
    bool clearArea = false,
    DateTime? dateOfBirth,
    Gender? gender,
    String? bankId,
    bool clearBank = false,
    double? latitude,
    double? longitude,
    bool? isActive,
    Set<String>? interests,
    bool? showNameInDonations,
    bool? termsAccepted,
    String? password,
  }) {
    return RegisterFormState(
      governorate: governorate ?? this.governorate,
      area: clearArea ? null : area ?? this.area,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      bankId: clearBank ? null : bankId ?? this.bankId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isActive: isActive ?? this.isActive,
      interests: interests ?? this.interests,
      showNameInDonations: showNameInDonations ?? this.showNameInDonations,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      password: password ?? this.password,
    );
  }
}
