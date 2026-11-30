import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../login/data/models/sign_up_request.dart';

/// Step 1 of registration: the form is not shown until a type is chosen (REG-1).
class AccountTypeSelector extends StatelessWidget {
  const AccountTypeSelector({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final AccountType? selected;
  final ValueChanged<AccountType> onSelected;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.accountTypeTitle,
          style: const TextStyle(
            color: Color(0xFFFFF7E4),
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          strings.accountTypeHint,
          style: const TextStyle(
            color: Color(0xAFD7E3D6),
            fontSize: 13,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 22),
        _TypeCard(
          type: AccountType.donor,
          icon: Icons.volunteer_activism_outlined,
          title: strings.accountTypeDonor,
          subtitle: strings.accountTypeDonorHint,
          selected: selected == AccountType.donor,
          onSelected: onSelected,
        ),
        const SizedBox(height: 14),
        _TypeCard(
          type: AccountType.charityOrg,
          icon: Icons.account_balance_outlined,
          title: strings.accountTypeCharity,
          subtitle: strings.accountTypeCharityHint,
          selected: selected == AccountType.charityOrg,
          onSelected: onSelected,
        ),
      ],
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.type,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onSelected,
  });

  final AccountType type;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final ValueChanged<AccountType> onSelected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onSelected(type),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected
              ? WaslColors.accent.withValues(alpha: 0.14)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? WaslColors.accent
                : Colors.white.withValues(alpha: 0.13),
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected ? WaslColors.accent : WaslColors.secondary,
              size: 26,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFFFFF7E4),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xB3D7E3D6),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? WaslColors.accent : const Color(0xB3D7E3D6),
            ),
          ],
        ),
      ),
    );
  }
}
