import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wasl/core/auth/data/auth_validators.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/widgets/auth_error_banner.dart';
import 'package:wasl/core/widgets/auth_panel.dart';
import 'package:wasl/core/widgets/auth_primary_button.dart';
import 'package:wasl/core/widgets/auth_text_field.dart';
import 'package:wasl/features/forgot_password/presentation/states/reset_password_state.dart';

/// Email field and submit action for the reset request.
class ResetPasswordForm extends StatelessWidget {
  const ResetPasswordForm({
    required this.formKey,
    required this.emailController,
    required this.state,
    required this.onSubmit,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final ResetPasswordState state;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return AuthPanel(
      child: Form(
        key: formKey,
        child: Column(
          children: [
            if (state.errorCode != null) ...[
              AuthErrorBanner(message: strings.authError(state.errorCode)),
              SizedBox(height: 14.sp),
            ],
            AuthTextField(
              controller: emailController,
              label: strings.authEmail,
              hint: strings.authEmailHint,
              prefixIcon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              ltr: true,
              onFieldSubmitted: (_) => onSubmit(),
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return strings.authEmailRequired;
                if (!looksLikeEmail(email)) return strings.authEmailInvalid;
                return null;
              },
            ),
            SizedBox(height: 16.sp),
            AuthPrimaryButton(
              label: strings.authSendReset,
              isLoading: state.isLoading,
              onPressed: onSubmit,
              icon: Icons.send_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
