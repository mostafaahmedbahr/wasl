import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../data/models/app_user.dart';
import '../../data/repos/auth_repository.dart';
import '../states/login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._repository) : super(LoginState.initial()) {
    _subscription = _repository.authStateChanges().listen(_onAuthChanged);
  }

  final AuthRepository _repository;
  StreamSubscription<AppUser?>? _subscription;

  void _onAuthChanged(AppUser? user) {
    if (isClosed) return;
    // A submit is already producing the definitive state. Do not let the
    // stream's initial null overwrite loading or a validation error.
    if (state.status == LoginStatus.loading ||
        state.status == LoginStatus.failure) {
      return;
    }
    if (user == null) {
      emit(
        state.copyWith(
          status: LoginStatus.unauthenticated,
          clearUser: true,
          clearError: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: LoginStatus.authenticated,
          user: user,
          clearError: true,
        ),
      );
    }
  }

  void emailChanged(String value) {
    emit(state.copyWith(email: value, clearError: true));
  }

  void obscurePasswordToggled() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  Future<void> submit({required String email, required String password}) async {
    final normalizedEmail = email.trim();
    if (normalizedEmail.isEmpty || password.isEmpty) {
      emit(
        state.copyWith(status: LoginStatus.failure, errorCode: 'empty_fields'),
      );
      return;
    }

    emit(
      state.copyWith(
        status: LoginStatus.loading,
        email: normalizedEmail,
        clearError: true,
      ),
    );

    try {
      final user = await _repository.signIn(
        email: normalizedEmail,
        password: password,
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            status: LoginStatus.authenticated,
            user: user,
            clearError: true,
          ),
        );
      }
    } on Failure catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(status: LoginStatus.failure, errorCode: error.message),
        );
      }
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    if (!isClosed) {
      emit(
        state.copyWith(
          status: LoginStatus.unauthenticated,
          clearUser: true,
          clearError: true,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
