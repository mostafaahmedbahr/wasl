enum RegisterStatus { initial, loading, success, failure }

class RegisterState {
  const RegisterState({
    required this.status,
    this.displayName = '',
    this.email = '',
    this.errorCode,
    this.obscurePassword = true,
    this.obscureConfirm = true,
  });

  final RegisterStatus status;
  final String displayName;
  final String email;
  final String? errorCode;
  final bool obscurePassword;
  final bool obscureConfirm;

  bool get isLoading => status == RegisterStatus.loading;

  factory RegisterState.initial() => const RegisterState(
        status: RegisterStatus.initial,
      );

  RegisterState copyWith({
    RegisterStatus? status,
    String? displayName,
    String? email,
    String? errorCode,
    bool clearError = false,
    bool? obscurePassword,
    bool? obscureConfirm,
  }) {
    return RegisterState(
      status: status ?? this.status,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      obscureConfirm: obscureConfirm ?? this.obscureConfirm,
    );
  }
}
