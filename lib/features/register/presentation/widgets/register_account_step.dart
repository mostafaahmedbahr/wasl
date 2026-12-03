import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_panel.dart';
import 'package:wasl/core/widgets/auth_primary_button.dart';
import 'package:wasl/features/register/presentation/cubit/register_cubit.dart';
import 'package:wasl/features/register/presentation/models/register_form_data.dart';
import 'package:wasl/features/register/presentation/widgets/register_login_prompt.dart';
import 'package:wasl/features/register/presentation/widgets/register_section_label.dart';
import 'package:wasl/features/register/presentation/widgets/register_shared_fields.dart';

/// Second sign-up step: identity, location and credentials (REG-3).
class RegisterAccountStep extends StatelessWidget {
  const RegisterAccountStep({
    required this.form,
    required this.onContinue,
    required this.onLogin,
    super.key,
  });

  final RegisterFormData form;
  final VoidCallback onContinue;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final progress = context.watch<RegisterCubit>().state;

    return Column(
      key: const ValueKey('register-account'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.authStepOf(progress.stepNumber, progress.totalSteps),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.accent,
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        SizedBox(height: 6.sp),
        Text(
          strings.authDetailsTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplash,
            fontSize: 24.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 6.sp),
        Text(
          strings.authDetailsSubtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.8),
            fontSize: 13.sp,
            height: 1.5,
          ),
        ),
        SizedBox(height: 18.sp),
        AuthPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RegisterSectionLabel(strings.authAccountSection),
              RegisterSharedFields(form: form),
              SizedBox(height: 16.sp),
              AuthPrimaryButton(
                label: strings.authContinue,
                icon: Icons.arrow_forward_rounded,
                onPressed: onContinue,
              ),
            ],
          ),
        ),
        SizedBox(height: 16.sp),
        RegisterLoginPrompt(onPressed: onLogin),
      ],
    );
  }
}
