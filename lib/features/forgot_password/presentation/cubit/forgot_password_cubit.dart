import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../login/data/repos/auth_repository.dart';
import '../states/forgot_password_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._repository) : super(ForgotPasswordState.initial());

  final AuthRepository _repository;

  void emailChanged(String value) {
    emit(state.copyWith(email: value, clearError: true));
  }

  Future<void> submit({required String email}) async {
    final normalizedEmail = email.trim();
    if (!normalizedEmail.contains('@')) {
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.failure,
          email: normalizedEmail,
          errorCode: 'invalid-email',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: ForgotPasswordStatus.loading,
        email: normalizedEmail,
        clearError: true,
      ),
    );

    try {
      await _repository.sendPasswordResetEmail(normalizedEmail);
      if (!isClosed) {
        emit(state.copyWith(status: ForgotPasswordStatus.success));
      }
    } on Failure catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: ForgotPasswordStatus.failure,
            errorCode: error.message,
          ),
        );
      }
    }
  }
}
