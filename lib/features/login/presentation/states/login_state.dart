import 'package:flutter/foundation.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';

enum LoginStatus { checking, idle, loading, authenticated, failure }

/// Login form and restored-session state.
@immutable
class LoginState {
  const LoginState({
    this.status = LoginStatus.idle,
    this.user,
    this.errorCode,
    this.isSigningOut = false,
  });

  final LoginStatus status;
  final AppUser? user;
  final String? errorCode;
  final bool isSigningOut;

  bool get isChecking => status == LoginStatus.checking;
  bool get isLoading => status == LoginStatus.loading;
  bool get hasFailed => status == LoginStatus.failure;
  bool get isAuthenticated =>
      status == LoginStatus.authenticated && user != null;

  LoginState copyWith({
    LoginStatus? status,
    AppUser? user,
    String? errorCode,
    bool clearError = false,
    bool clearUser = false,
    bool? isSigningOut,
  }) {
    return LoginState(
      status: status ?? this.status,
      user: clearUser ? null : user ?? this.user,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
      isSigningOut: isSigningOut ?? this.isSigningOut,
    );
  }
}
