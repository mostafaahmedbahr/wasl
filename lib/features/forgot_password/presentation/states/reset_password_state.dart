import 'package:flutter/foundation.dart';

enum ResetPasswordStatus { idle, loading, sent, failure }

@immutable
class ResetPasswordState {
  const ResetPasswordState({
    this.status = ResetPasswordStatus.idle,
    this.errorCode,
  });

  final ResetPasswordStatus status;
  final String? errorCode;

  bool get isLoading => status == ResetPasswordStatus.loading;
  bool get isSent => status == ResetPasswordStatus.sent;
  bool get hasFailed => status == ResetPasswordStatus.failure;

  ResetPasswordState copyWith({
    ResetPasswordStatus? status,
    String? errorCode,
    bool clearError = false,
  }) {
    return ResetPasswordState(
      status: status ?? this.status,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
    );
  }
}
