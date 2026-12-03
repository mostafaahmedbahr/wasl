import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/widgets/auth_page.dart';
import 'package:wasl/core/widgets/auth_top_bar.dart';
import 'package:wasl/features/bottom_nav/presentation/views/bottom_nav_view.dart';
import 'package:wasl/features/forgot_password/presentation/views/forgot_password_view.dart';
import 'package:wasl/features/login/data/repos/login_repository.dart';
import 'package:wasl/features/login/presentation/cubit/login_cubit.dart';
import 'package:wasl/features/login/presentation/states/login_state.dart';
import 'package:wasl/features/login/presentation/widgets/login_checking_session.dart';
import 'package:wasl/features/login/presentation/widgets/login_footer.dart';
import 'package:wasl/features/login/presentation/widgets/login_form.dart';
import 'package:wasl/features/login/presentation/widgets/login_header.dart';
import 'package:wasl/features/register/presentation/views/register_view.dart';

/// Email/password sign-in with session restore and sign-out.
class LoginView extends StatelessWidget {
  const LoginView({this.repository, super.key});

  /// Optional injection for tests; the app provides the Firebase adapter.
  final LoginRepository? repository;

  @override
  Widget build(BuildContext context) {
    final authRepository = repository ?? sl<LoginRepository>();

    return BlocProvider(
      create: (_) => LoginCubit(authRepository)..restore(),
      child: _LoginScreen(repository: authRepository),
    );
  }
}

class _LoginScreen extends StatefulWidget {
  const _LoginScreen({required this.repository});

  final LoginRepository repository;

  @override
  State<_LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<_LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<LoginCubit>().signIn(
      email: _email.text,
      password: _password.text,
    );
  }

  void _openRegister() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const RegisterView()));
  }

  void _openForgotPassword() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const ForgotPasswordView()));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginCubit, LoginState>(
      listenWhen: (previous, current) =>
          previous.isAuthenticated != current.isAuthenticated,
      listener: (context, state) {
        // Never keep credentials in memory after signing in or out.
        _password.clear();
        if (!state.isAuthenticated) _email.clear();
      },
      child: context.watch<LoginCubit>().state.isAuthenticated
          ? _buildSignedIn(context)
          : AuthPage(
              child: Column(
                children: [
                  const AuthTopBar(),
                  SizedBox(height: context.screen.sp(26)),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: context.watch<LoginCubit>().state.isChecking
                        ? const LoginCheckingSession(key: ValueKey('checking'))
                        : _buildForm(context),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSignedIn(BuildContext context) {
    final state = context.watch<LoginCubit>().state;

    // Signed-in accounts land on the WASL shell; its bottom nav items are
    // driven by the account type until each tab ships its own feature.
    return BottomNavView(
      user: state.user!,
      onSignOut: context.read<LoginCubit>().signOut,
      isSigningOut: state.isSigningOut,
      signOutErrorCode: state.errorCode,
    );
  }

  Widget _buildForm(BuildContext context) {
    final state = context.watch<LoginCubit>().state;

    return Column(
      key: const ValueKey('login-form'),
      children: [
        const LoginHeader(),
        SizedBox(height: context.screen.sp(22)),
        LoginForm(
          formKey: _formKey,
          emailController: _email,
          passwordController: _password,
          state: state,
          obscurePassword: _obscurePassword,
          onToggleObscure: () =>
              setState(() => _obscurePassword = !_obscurePassword),
          onSubmit: _submit,
          onForgotPassword: _openForgotPassword,
        ),
        SizedBox(height: context.screen.sp(18)),
        LoginFooter(onRegister: _openRegister),
      ],
    );
  }
}
