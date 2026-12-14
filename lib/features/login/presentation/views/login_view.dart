import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wasl/features/staff/presentation/views/set_password_view.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/auth_page.dart';
import 'package:wasl/core/widgets/auth_top_bar.dart';
import 'package:wasl/core/widgets/obscure_toggle_builder.dart';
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

/// The result of a session check already made elsewhere (the launch
/// splash): [user] is `null` when nobody is signed in.
class RestoredSession {
  const RestoredSession(this.user);

  final AppUser? user;
}

/// Email/password sign-in with session restore and sign-out.
class LoginView extends StatelessWidget {
  const LoginView({this.repository, this.restoredSession, super.key});

  /// Optional injection for tests; the app provides the Firebase adapter.
  final LoginRepository? repository;

  /// When set, the screen opens straight on the form or the app shell
  /// instead of checking the session again.
  final RestoredSession? restoredSession;

  @override
  Widget build(BuildContext context) {
    final authRepository = repository ?? sl<LoginRepository>();

    return BlocProvider(
      create: (_) {
        final cubit = LoginCubit(authRepository);
        final session = restoredSession;
        if (session == null) {
          cubit.restore();
        } else {
          cubit.adopt(session.user);
        }
        return cubit;
      },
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
          previous.isLoading && current.isAuthenticated,
      listener: (context, _) {
        AppToast.show(context, message: context.stringsNow.authLoginSuccess);
      },
      child: BlocListener<LoginCubit, LoginState>(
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
                    SizedBox(height: 26.sp),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 320),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: context.watch<LoginCubit>().state.isChecking
                          ? const LoginCheckingSession(
                              key: ValueKey('checking'),
                            )
                          : _buildForm(context),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildSignedIn(BuildContext context) {
    final state = context.watch<LoginCubit>().state;

    // A staff member on the charity's temporary password chooses their own
    // first (docs v1.9).
    if (state.user!.mustChangePassword) {
      return SetPasswordView(
        user: state.user!,
        onDone: context.read<LoginCubit>().updateUser,
        onSignOut: context.read<LoginCubit>().signOut,
      );
    }

    // Signed-in accounts land on the WASL shell; its bottom nav items are
    // driven by the account type until each tab ships its own feature.
    return BottomNavView(
      user: state.user!,
      onSignOut: context.read<LoginCubit>().signOut,
      onUserUpdated: context.read<LoginCubit>().updateUser,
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
        SizedBox(height: 22.sp),
        ObscureToggleBuilder(
          builder: (context, obscure, toggle) => LoginForm(
            formKey: _formKey,
            emailController: _email,
            passwordController: _password,
            state: state,
            obscurePassword: obscure,
            onToggleObscure: toggle,
            onSubmit: _submit,
            onForgotPassword: _openForgotPassword,
          ),
        ),
        SizedBox(height: 18.sp),
        LoginFooter(onRegister: _openRegister),
      ],
    );
  }
}
