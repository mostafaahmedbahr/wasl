import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Live checklist of the strong-password rules (matches `isStrongPassword`).
class RegisterPasswordRequirements extends StatelessWidget {
  const RegisterPasswordRequirements({required this.password, super.key});

  final String password;

  static final List<_Requirement> _requirements = <_Requirement>[
    _Requirement(
      ar: '8 أحرف على الأقل',
      en: 'At least 8 characters',
      test: (p) => p.length >= 8,
    ),
    _Requirement(
      ar: 'حرف كبير',
      en: '1 uppercase letter',
      test: (p) => RegExp(r'[A-Z]').hasMatch(p),
    ),
    _Requirement(
      ar: 'حرف صغير',
      en: '1 lowercase letter',
      test: (p) => RegExp(r'[a-z]').hasMatch(p),
    ),
    _Requirement(
      ar: 'رقم',
      en: '1 number',
      test: (p) => RegExp(r'[0-9]').hasMatch(p),
    ),
    _Requirement(
      ar: 'رمز خاص',
      en: '1 special character',
      test: (p) => RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(p),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isArabic = context.strings.isArabic;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final requirement in _requirements)
          _RequirementRow(
            label: isArabic ? requirement.ar : requirement.en,
            passed: requirement.test(password),
          ),
      ],
    );
  }
}

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({required this.label, required this.passed});

  final String label;
  final bool passed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.r),
      child: Row(
        children: [
          Icon(
            passed ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 14.r,
            color: passed
                ? AppColors.accent
                : AppColors.onSplashMuted.withValues(alpha: 0.4),
          ),
          SizedBox(width: 4.r),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: passed
                    ? AppColors.accent
                    : AppColors.onSplashMuted.withValues(alpha: 0.6),
                fontSize: 10.sp,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Requirement {
  const _Requirement({required this.ar, required this.en, required this.test});

  final String ar;
  final String en;
  final bool Function(String) test;
}
