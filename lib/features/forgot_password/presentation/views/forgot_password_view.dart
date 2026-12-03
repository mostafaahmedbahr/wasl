import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_page.dart';
import 'package:wasl/core/widgets/auth_top_bar.dart';
import 'package:wasl/features/forgot_password/data/repos/reset_password_repository.dart';
import 'package:wasl/features/forgot_password/presentation/cubit/reset_password_cubit.dart';
import 'package:wasl/features/forgot_password/presentation/states/reset_password_state.dart';
import 'package:wasl/features/forgot_password/presentation/widgets/reset_password_form.dart';
import 'package:wasl/features/forgot_password/presentation/widgets/reset_password_header.dart';
import 'package:wasl/features/forgot_password/presentation/widgets/reset_password_sent.dart';
import 'package:wasl/features/login/presentation/views/login_view.dart';

/// Neutral password-reset flow (REG-11).
class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({this.repository, super.key});

  /// Optional injection for tests; the app provides the Firebase adapter.
  final ResetPasswordRepository? repository;

  @override
  Widget build(BuildContext context) {
    final authRepository = repository ?? sl<ResetPasswordRepository>();

    return BlocProvider(
      create: (_) => ResetPasswordCubit(authRepository),
      child: _ForgotPasswordScreen(repository: authRepository),
    );
  }
}

class _ForgotPasswordScreen extends StatefulWidget {
  const _ForgotPasswordScreen({required this.repository});

  final ResetPasswordRepository repository;

  @override
  State<_ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<_ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _backToLogin() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    navigator.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginView()),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<ResetPasswordCubit>().send(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ResetPasswordCubit, ResetPasswordState>(
      builder: (context, state) {
        return AuthPage(
          child: Column(
            children: [
              AuthTopBar(onBack: _backToLogin),
              SizedBox(height: 26.sp),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                child: state.isSent
                    ? ResetPasswordSent(
                        key: const ValueKey('reset-sent'),
                        onBackToSignIn: _backToLogin,
                      )
                    : _buildForm(context, state),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildForm(BuildContext context, ResetPasswordState state) {
    final strings = context.strings;

    return Column(
      key: const ValueKey('reset-form'),
      children: [
        const ResetPasswordHeader(),
        SizedBox(height: 22.sp),
        ResetPasswordForm(
          formKey: _formKey,
          emailController: _email,
          state: state,
          onSubmit: _submit,
        ),
        SizedBox(height: 14.sp),
        TextButton(
          onPressed: _backToLogin,
          style: TextButton.styleFrom(foregroundColor: AppColors.accent),
          child: Text(strings.authBackToSignIn),
        ),
      ],
    );
  }
}
