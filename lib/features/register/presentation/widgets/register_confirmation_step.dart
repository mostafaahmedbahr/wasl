import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/core/widgets/inputs/app_dropdown_field.dart';
import 'package:wasl/core/widgets/app_error_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/register/presentation/widgets/register_login_prompt.dart';
import 'package:wasl/features/register/presentation/widgets/register_section_label.dart';
import 'package:wasl/features/register/presentation/widgets/register_website_field.dart';

import 'package:wasl/core/validators/input_validators.dart';
import '../../../../core/auth/data/registration_catalog.dart';
import '../../../../core/widgets/auth_panel.dart';
import '../../../../core/widgets/auth_primary_button.dart';
import '../cubit/register_form_cubit.dart';
import '../models/register_form_data.dart';
import '../states/register_state.dart';

/// Fourth sign-up step: website and donation details (REG-4).
class RegisterConfirmationStep extends StatelessWidget {
  const RegisterConfirmationStep({
    required this.form,
    required this.state,
    required this.onContinue,
    required this.onSubmit,
    required this.onChangeType,
    required this.onLogin,
    super.key,
  });

  final RegisterFormData form;
  final RegisterState state;
  final VoidCallback onContinue;
  final VoidCallback onSubmit;
  final VoidCallback onChangeType;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final formCubit = context.read<RegisterFormCubit>();
    final bankId = context.watch<RegisterFormCubit>().state.bankId;

    return Column(
      key: const ValueKey('register-confirmation'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.authStepOf(state.stepNumber, state.totalSteps),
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
          strings.authExtraTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplash,
            fontSize: 24.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 6.sp),
        Text(
          strings.authExtraSubtitle,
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
              // Website URL
              RegisterWebsiteUrl(form: form),
              SizedBox(height: 16.sp),

              // Donation/bank account fields
              RegisterSectionLabel(strings.authDonationSection),
              AppTextField(
                controller: form.organizationBankAccountNumber,
                label:
                    '${strings.authBankAccountNumber} (${strings.authOptional})',
                prefixIcon: Icons.account_balance_wallet_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                ltr: true,
                validator: (value) {
                  final digits = normalizeBankAccountNumber(value ?? '');
                  if (digits.isEmpty) {
                    return formCubit.state.bankId == null
                        ? null
                        : strings.authBankAccountRequired;
                  }
                  return isValidBankAccountNumber(digits)
                      ? null
                      : strings.authBankAccountInvalid;
                },
              ),
              SizedBox(height: 12.sp),

              // Bank name (simplified - always shown)
              AppDropdownField<String>(
                key: ValueKey('bank-${bankId ?? 'none'}'),
                initialValue: bankId,
                label: '${strings.authBankName} (${strings.authOptional})',
                hint: strings.authBankName,
                prefixIcon: Icons.account_balance_outlined,
                items: [
                  for (final bank in RegistrationCatalog.banks)
                    DropdownMenuItem<String>(
                      value: bank.id,
                      child: Text(bank.label(strings.isArabic)),
                    ),
                ],
                onChanged: formCubit.selectBank,
                validator: (value) {
                  final digits = normalizeBankAccountNumber(
                    form.organizationBankAccountNumber.text,
                  );
                  if (value == null && digits.isNotEmpty) {
                    return strings.authBankRequired;
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.sp),
              if (state.errorCode != null) ...[
                SizedBox(height: 12.sp),
                AppErrorBanner(message: strings.authError(state.errorCode)),
              ],
              SizedBox(height: 16.sp),
              AuthPrimaryButton(
                label: strings.authSubmit,
                isLoading: state.isSubmitting,
                onPressed: onSubmit,
                icon: Icons.person_add_alt_1_rounded,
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
