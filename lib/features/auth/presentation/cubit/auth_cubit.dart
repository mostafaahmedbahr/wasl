import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/sign_in.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/watch_auth.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this._signIn,
    required this._watchAuth,
    required this._signOut,
  }) : super(const AuthInitial());

  final SignIn _signIn;
  final WatchAuth _watchAuth;
  final SignOut _signOut;
  StreamSubscription<AppUser?>? _subscription;

  void start() {
    _subscription?.cancel();
    emit(const AuthUnauthenticated());
    _subscription = _watchAuth().listen(
      (user) => emit(user == null ? const AuthUnauthenticated() : AuthAuthenticated(user)),
      onError: (_) => emit(const AuthError('stream_error')),
    );
  }

  Future<void> signIn({required String email, required String password}) async {
    emit(const AuthLoading());
    try {
      final user = await _signIn(email: email, password: password);
      emit(AuthAuthenticated(user));
    } on Failure catch (failure) {
      emit(AuthError(failure.message));
    } catch (_) {
      emit(const AuthError('unknown_error'));
    }
  }

  Future<void> signOut() => _signOut();

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
