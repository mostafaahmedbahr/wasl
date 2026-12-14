import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/login/data/models/login_credentials.dart';
import 'package:wasl/features/login/data/repos/login_repository.dart';
import 'package:wasl/features/login/presentation/states/login_state.dart';

/// Owns sign-in, session restore and sign-out.
class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._repository) : super(const LoginState());

  final LoginRepository _repository;

  /// Restores a persisted Firebase session when the login screen opens.
  Future<void> restore() async {
    emit(state.copyWith(status: LoginStatus.checking, clearError: true));

    try {
      final user = await _repository.currentUser();
      if (isClosed) return;

      if (user == null) {
        emit(
          state.copyWith(
            status: LoginStatus.idle,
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
    } on AuthFailure catch (failure) {
      // A stopped account starts on the form with the reason.
      if (!isClosed) {
        emit(
          state.copyWith(
            status: LoginStatus.idle,
            clearUser: true,
            errorCode: failure.code,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: LoginStatus.idle,
            clearUser: true,
            clearError: true,
          ),
        );
      }
    }
  }

  /// Adopts a profile the signed-in user just saved (for example the
  /// charity editing its details), so every tab sees the new values.
  void updateUser(AppUser user) {
    if (!state.isAuthenticated || state.user?.uid != user.uid) return;
    emit(state.copyWith(user: user));
  }

  /// Takes a session that was already checked (at launch) without asking
  /// the repository again.
  void adopt(AppUser? user) {
    emit(
      user == null
          ? const LoginState()
          : LoginState(status: LoginStatus.authenticated, user: user),
    );
  }

  Future<void> signIn({required String email, required String password}) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: LoginStatus.loading, clearError: true));

    try {
      final user = await _repository.signIn(
        LoginCredentials(email: email, password: password),
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: LoginStatus.authenticated,
          user: user,
          clearError: true,
        ),
      );
    } on AuthFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(status: LoginStatus.failure, errorCode: failure.code),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(status: LoginStatus.failure, errorCode: 'unknown'));
      }
    }
  }

  Future<void> signOut() async {
    if (state.isSigningOut) return;
    emit(state.copyWith(isSigningOut: true, clearError: true));

    try {
      await _repository.signOut();
      if (!isClosed) emit(const LoginState());
    } on AuthFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isSigningOut: false, errorCode: failure.code));
      }
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(isSigningOut: false, errorCode: 'sign_out_failed'));
      }
    }
  }

  void clearError() => emit(state.copyWith(clearError: true));
}
