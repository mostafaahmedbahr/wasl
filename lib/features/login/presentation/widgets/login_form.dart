import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/core/widgets/app_error_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wasl/core/validators/input_validators.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_panel.dart';
import 'package:wasl/core/widgets/auth_primary_button.dart';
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
    final strings = context.strings;

    return AuthPanel(
      child: Form(
        key: formKey,
        child: Column(
          children: [
            if (state.errorCode != null) ...[
              AppErrorBanner(message: strings.authError(state.errorCode)),
              SizedBox(height: 14.sp),
            ],
            AppTextField(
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
            SizedBox(height: 14.sp),
            AppTextField(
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
                  padding: EdgeInsets.symmetric(horizontal: 4.r, vertical: 8.r),
                  textStyle: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(strings.authForgotPassword),
              ),
            ),
            SizedBox(height: 4.sp),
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
