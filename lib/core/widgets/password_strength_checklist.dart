import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/validators/password_policy.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';

/// Compact live feedback under a new-password field: a strength bar and one
/// pill per [PasswordRule] that turns green with a check once satisfied.
///
/// Stateless: feed it the [PasswordCheck] held in a cubit state.
class PasswordStrengthChecklist extends StatelessWidget {
  const PasswordStrengthChecklist({
    required this.check,
    this.tone = AppInputTone.dark,
    super.key,
  });

  final PasswordCheck check;
  final AppInputTone tone;

  static const Duration _duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = _Palette.of(tone);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StrengthBar(check: check, palette: palette),
        SizedBox(height: 8.r),
        Wrap(
          spacing: 6.r,
          runSpacing: 6.r,
          children: [
            for (final rule in PasswordRule.values)
              _RulePill(
                label: strings.passwordRuleLabel(rule),
                met: check.isMet(rule),
                palette: palette,
              ),
          ],
        ),
      ],
    );
  }
}

class _StrengthBar extends StatelessWidget {
  const _StrengthBar({required this.check, required this.palette});

  final PasswordCheck check;
  final _Palette palette;

  static const int _segments = 4;

  @override
  Widget build(BuildContext context) {
    final strength = check.strength;
    final filled = strength.index; // empty=0 … strong=4
    final color = palette.strengthColor(strength);

    return Row(
      children: [
        for (var i = 0; i < _segments; i++) ...[
          if (i != 0) SizedBox(width: 4.r),
          Expanded(
            child: AnimatedContainer(
              duration: PasswordStrengthChecklist._duration,
              height: 4.r,
              decoration: BoxDecoration(
                color: i < filled ? color : palette.track,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
        ],
        SizedBox(width: 8.r),
        AnimatedSwitcher(
          duration: PasswordStrengthChecklist._duration,
          child: Text(
            context.strings.passwordStrengthLabel(strength),
            key: ValueKey(strength),
            style: TextStyle(
              color: strength == PasswordStrength.empty ? palette.muted : color,
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _RulePill extends StatelessWidget {
  const _RulePill({
    required this.label,
    required this.met,
    required this.palette,
  });

  final String label;
  final bool met;
  final _Palette palette;

  @override
  Widget build(BuildContext context) {
    final color = met ? palette.success : palette.muted;

    return Semantics(
      checked: met,
      child: AnimatedContainer(
        duration: PasswordStrengthChecklist._duration,
        padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 4.r),
        decoration: BoxDecoration(
          color: met ? palette.success.withValues(alpha: 0.14) : palette.track,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: color.withValues(alpha: met ? 0.6 : 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: PasswordStrengthChecklist._duration,
              child: Icon(
                met ? Icons.check_rounded : Icons.circle_outlined,
                key: ValueKey(met),
                size: 12.r,
                color: color,
              ),
            ),
            SizedBox(width: 4.r),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10.5.sp,
                fontWeight: met ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Palette {
  const _Palette({
    required this.success,
    required this.muted,
    required this.track,
    required this.weak,
    required this.fair,
  });

  factory _Palette.of(AppInputTone tone) => switch (tone) {
    AppInputTone.dark => _Palette(
      success: AppColors.secondary,
      muted: AppColors.onSplashMuted.withValues(alpha: 0.7),
      track: Colors.white.withValues(alpha: 0.08),
      weak: AppColors.onSplashError,
      fair: AppColors.accent,
    ),
    AppInputTone.light => _Palette(
      success: AppColors.primary,
      muted: AppColors.muted,
      track: AppColors.border.withValues(alpha: 0.6),
      weak: AppColors.error,
      fair: AppColors.accent,
    ),
  };

  final Color success;
  final Color muted;
  final Color track;
  final Color weak;
  final Color fair;

  Color strengthColor(PasswordStrength strength) => switch (strength) {
    PasswordStrength.empty || PasswordStrength.weak => weak,
    PasswordStrength.fair => fair,
    PasswordStrength.good || PasswordStrength.strong => success,
  };
}

/// Bilingual labels for the password policy.
extension PasswordPolicyStrings on AppStrings {
  String passwordRuleLabel(PasswordRule rule) => switch (rule) {
    PasswordRule.minLength =>
      isArabic
          ? '${PasswordRule.minimumLength} أحرف+'
          : '${PasswordRule.minimumLength}+ chars',
    PasswordRule.uppercase => isArabic ? 'حرف كبير A' : 'Uppercase A',
    PasswordRule.lowercase => isArabic ? 'حرف صغير a' : 'Lowercase a',
    PasswordRule.digit => isArabic ? 'رقم 1' : 'Number 1',
    PasswordRule.symbol => isArabic ? 'رمز #' : 'Symbol #',
  };

  String passwordStrengthLabel(PasswordStrength strength) => switch (strength) {
    PasswordStrength.empty => isArabic ? 'القوة' : 'Strength',
    PasswordStrength.weak => isArabic ? 'ضعيفة' : 'Weak',
    PasswordStrength.fair => isArabic ? 'متوسطة' : 'Fair',
    PasswordStrength.good => isArabic ? 'جيدة' : 'Good',
    PasswordStrength.strong => isArabic ? 'قوية' : 'Strong',
  };

  /// Short field error; the checklist shows exactly what is missing.
  String get passwordPolicyError => isArabic
      ? 'كلمة المرور لا تستوفي الشروط الموضحة بالأسفل'
      : 'Password does not meet the rules below';
}
