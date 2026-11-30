import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../login/data/repos/auth_repository.dart';
import '../states/register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._repository) : super(RegisterState.initial());

  final AuthRepository _repository;

  void displayNameChanged(String value) {
    emit(state.copyWith(displayName: value, clearError: true));
  }

  void emailChanged(String value) {
    emit(state.copyWith(email: value, clearError: true));
  }

  void passwordVisibilityToggled() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  void confirmVisibilityToggled() {
    emit(state.copyWith(obscureConfirm: !state.obscureConfirm));
  }

  Future<void> submit({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final name = displayName.trim();
    final normalizedEmail = email.trim();

    if (name.isEmpty ||
        normalizedEmail.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      emit(state.copyWith(
        status: RegisterStatus.failure,
        displayName: name,
        email: normalizedEmail,
        errorCode: 'empty_fields',
      ));
      return;
    }
    if (password != confirmPassword) {
      emit(state.copyWith(
        status: RegisterStatus.failure,
        displayName: name,
        email: normalizedEmail,
        errorCode: 'password_mismatch',
      ));
      return;
    }
    if (password.length < 6) {
      emit(state.copyWith(
        status: RegisterStatus.failure,
        displayName: name,
        email: normalizedEmail,
        errorCode: 'weak-password',
      ));
      return;
    }

    emit(state.copyWith(
      status: RegisterStatus.loading,
      displayName: name,
      email: normalizedEmail,
      clearError: true,
    ));

    try {
      await _repository.register(
        email: normalizedEmail,
        password: password,
        displayName: name,
      );
      if (!isClosed) {
        emit(state.copyWith(status: RegisterStatus.success));
      }
    } on Failure catch (error) {
      if (!isClosed) {
        emit(state.copyWith(
          status: RegisterStatus.failure,
          errorCode: error.message,
        ));
      }
    }
  }
}
