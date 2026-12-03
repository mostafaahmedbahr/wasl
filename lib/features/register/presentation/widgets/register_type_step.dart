import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_panel.dart';
import 'package:wasl/core/widgets/auth_primary_button.dart';
import 'package:wasl/features/register/presentation/widgets/auth_account_type_card.dart';
import 'package:wasl/features/register/presentation/widgets/register_login_prompt.dart';

/// First sign-up step: explicit account type selection (REG-1).
class RegisterTypeStep extends StatelessWidget {
  const RegisterTypeStep({
    required this.selected,
    required this.onSelect,
    required this.onContinue,
    required this.onLogin,
    super.key,
  });

  final AccountType? selected;
  final ValueChanged<AccountType> onSelect;
  final VoidCallback onContinue;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Column(
      key: const ValueKey('register-type'),
      children: [
        Text(
          strings.authRegisterTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplash,
            fontSize: 25.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 8.sp),
        Text(
          strings.authRegisterSubtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.8),
            fontSize: 13.5.sp,
            height: 1.55,
          ),
        ),
        SizedBox(height: 20.sp),
        AuthPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.authChooseTypeTitle,
                style: TextStyle(
                  color: AppColors.onSplash,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 5.sp),
              Text(
                strings.authChooseTypeSubtitle,
                style: TextStyle(
                  color: AppColors.onSplashMuted.withValues(alpha: 0.78),
                  fontSize: 12.5.sp,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 16.sp),
              AuthAccountTypeCard(
                title: strings.authDonor,
                hint: strings.authDonorHint,
                icon: Icons.volunteer_activism_rounded,
                selected: selected == AccountType.donor,
                onTap: () => onSelect(AccountType.donor),
              ),
              SizedBox(height: 10.sp),
              AuthAccountTypeCard(
                title: strings.authCharity,
                hint: strings.authCharityHint,
                icon: Icons.apartment_rounded,
                selected: selected == AccountType.charityOrg,
                onTap: () => onSelect(AccountType.charityOrg),
              ),
              SizedBox(height: 18.sp),
              AuthPrimaryButton(
                label: strings.authContinue,
                icon: Icons.arrow_forward_rounded,
                onPressed: selected == null ? null : onContinue,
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
