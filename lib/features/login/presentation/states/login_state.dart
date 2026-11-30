import '../../data/models/app_user.dart';

enum LoginStatus { initial, loading, authenticated, unauthenticated, failure }

class LoginState {
  const LoginState({
    required this.status,
    this.email = '',
    this.user,
    this.errorCode,
    this.obscurePassword = true,
  });

  final LoginStatus status;
  final String email;
  final AppUser? user;
  final String? errorCode;
  final bool obscurePassword;

  bool get isLoading => status == LoginStatus.loading;
  bool get isAuthenticated =>
      status == LoginStatus.authenticated && user != null;

  factory LoginState.initial() => const LoginState(status: LoginStatus.initial);

  LoginState copyWith({
    LoginStatus? status,
    String? email,
    AppUser? user,
    bool clearUser = false,
    String? errorCode,
    bool clearError = false,
    bool? obscurePassword,
  }) {
    return LoginState(
      status: status ?? this.status,
      email: email ?? this.email,
      user: clearUser ? null : (user ?? this.user),
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
      obscurePassword: obscurePassword ?? this.obscurePassword,
    );
  }
}
