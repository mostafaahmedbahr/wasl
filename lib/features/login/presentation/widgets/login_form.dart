import 'package:flutter/material.dart';
import 'package:wasl/core/auth/data/auth_validators.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_error_banner.dart';
import 'package:wasl/core/widgets/auth_panel.dart';
import 'package:wasl/core/widgets/auth_primary_button.dart';
import 'package:wasl/core/widgets/auth_text_field.dart';
import 'package:wasl/features/login/presentation/states/login_state.dart';

/// Email/password fields, inline error and submit action.
class LoginForm extends StatelessWidget {
  const LoginForm({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.state,
    required this.obscurePassword,
    required this.onToggleObscure,
    required this.onSubmit,
    required this.onForgotPassword,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final LoginState state;
  final bool obscurePassword;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;
  final VoidCallback onForgotPassword;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;

    return AuthPanel(
      child: Form(
        key: formKey,
        child: Column(
          children: [
            if (state.errorCode != null) ...[
              AuthErrorBanner(message: strings.authError(state.errorCode)),
              SizedBox(height: screen.sp(14)),
            ],
            AuthTextField(
              controller: emailController,
              label: strings.authEmail,
              hint: strings.authEmailHint,
              prefixIcon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              ltr: true,
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return strings.authEmailRequired;
                if (!looksLikeEmail(email)) return strings.authEmailInvalid;
                return null;
              },
            ),
            SizedBox(height: screen.sp(14)),
            AuthTextField(
              controller: passwordController,
              label: strings.authPassword,
              hint: strings.authPasswordHint,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: obscurePassword,
              onToggleObscure: onToggleObscure,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              ltr: true,
              onFieldSubmitted: (_) => onSubmit(),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return strings.authPasswordRequired;
                }
                return null;
              },
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: onForgotPassword,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.accent,
                  padding: EdgeInsets.symmetric(
                    horizontal: screen.scale(4),
                    vertical: screen.scale(8),
                  ),
                  textStyle: TextStyle(
                    fontSize: screen.sp(12.5),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(strings.authForgotPassword),
              ),
            ),
            SizedBox(height: screen.sp(4)),
            AuthPrimaryButton(
              label: strings.authSignIn,
              isLoading: state.isLoading,
              onPressed: onSubmit,
              icon: Icons.login_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
