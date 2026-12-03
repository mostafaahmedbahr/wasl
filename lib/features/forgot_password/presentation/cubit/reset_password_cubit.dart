import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/forgot_password/data/models/password_reset_request.dart';
import 'package:wasl/features/forgot_password/data/repos/reset_password_repository.dart';
import 'package:wasl/features/forgot_password/presentation/states/reset_password_state.dart';

/// Sends a neutral password-reset link (REG-11).
class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  ResetPasswordCubit(this._repository) : super(const ResetPasswordState());

  final ResetPasswordRepository _repository;

  Future<void> send(String email) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: ResetPasswordStatus.loading, clearError: true));

    try {
      await _repository.sendPasswordReset(PasswordResetRequest(email));
      if (!isClosed) {
        emit(
          state.copyWith(status: ResetPasswordStatus.sent, clearError: true),
        );
      }
    } on AuthFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: ResetPasswordStatus.failure,
            errorCode: failure.code,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: ResetPasswordStatus.failure,
            errorCode: 'unknown',
          ),
        );
      }
    }
  }

  void reset() => emit(const ResetPasswordState());
}
