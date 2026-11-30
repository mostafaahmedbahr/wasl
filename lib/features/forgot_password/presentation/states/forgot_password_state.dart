enum ForgotPasswordStatus { initial, loading, success, failure }

class ForgotPasswordState {
  const ForgotPasswordState({
    required this.status,
    this.email = '',
    this.errorCode,
  });

  final ForgotPasswordStatus status;
  final String email;
  final String? errorCode;

  bool get isLoading => status == ForgotPasswordStatus.loading;

  factory ForgotPasswordState.initial() => const ForgotPasswordState(
        status: ForgotPasswordStatus.initial,
      );

  ForgotPasswordState copyWith({
    ForgotPasswordStatus? status,
    String? email,
    String? errorCode,
    bool clearError = false,
  }) {
    return ForgotPasswordState(
      status: status ?? this.status,
      email: email ?? this.email,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
    );
  }
}
