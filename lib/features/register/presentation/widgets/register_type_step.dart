import 'package:flutter/material.dart';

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
    final screen = context.screen;
    final strings = context.strings;

    return Column(
      key: const ValueKey('register-type'),
      children: [
        Text(
          strings.authRegisterTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplash,
            fontSize: screen.sp(25),
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: screen.sp(8)),
        Text(
          strings.authRegisterSubtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.8),
            fontSize: screen.sp(13.5),
            height: 1.55,
          ),
        ),
        SizedBox(height: screen.sp(20)),
        AuthPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.authChooseTypeTitle,
                style: TextStyle(
                  color: AppColors.onSplash,
                  fontSize: screen.sp(16),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: screen.sp(5)),
              Text(
                strings.authChooseTypeSubtitle,
                style: TextStyle(
                  color: AppColors.onSplashMuted.withValues(alpha: 0.78),
                  fontSize: screen.sp(12.5),
                  height: 1.5,
                ),
              ),
              SizedBox(height: screen.sp(16)),
              AuthAccountTypeCard(
                title: strings.authDonor,
                hint: strings.authDonorHint,
                icon: Icons.volunteer_activism_rounded,
                selected: selected == AccountType.donor,
                onTap: () => onSelect(AccountType.donor),
              ),
              SizedBox(height: screen.sp(10)),
              AuthAccountTypeCard(
                title: strings.authCharity,
                hint: strings.authCharityHint,
                icon: Icons.apartment_rounded,
                selected: selected == AccountType.charityOrg,
                onTap: () => onSelect(AccountType.charityOrg),
              ),
              SizedBox(height: screen.sp(18)),
              AuthPrimaryButton(
                label: strings.authContinue,
                icon: Icons.arrow_forward_rounded,
                onPressed: selected == null ? null : onContinue,
              ),
            ],
          ),
        ),
        SizedBox(height: screen.sp(16)),
        RegisterLoginPrompt(onPressed: onLogin),
      ],
    );
  }
}
