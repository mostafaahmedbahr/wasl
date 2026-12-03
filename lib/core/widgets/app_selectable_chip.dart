import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';

/// Selectable chip/tile shared by single- and multi-choice pickers.
///
/// Selected uses the primary-button gold ([AppColors.accent] with
/// [AppColors.onAccent] foreground, as in `AuthPrimaryButton`); unselected
/// stays neutral for the surface [tone]. Colors animate between states.
class AppSelectableChip extends StatelessWidget {
  const AppSelectableChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.tone = AppInputTone.dark,
    this.fontSize = 13,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final AppInputTone tone;
  final double fontSize;

  static const Duration _duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final palette = _ChipPalette.of(tone);
    final foreground = selected ? AppColors.onAccent : palette.foreground;
    final radius = BorderRadius.circular(12.r);

    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: _duration,
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : palette.background,
          borderRadius: radius,
          border: Border.all(
            color: selected ? AppColors.accent : palette.border,
            width: 1.2,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.28),
                    blurRadius: 10.r,
                    offset: Offset(0, 3.r),
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.r, vertical: 10.r),
              child: AnimatedDefaultTextStyle(
                duration: _duration,
                style: TextStyle(
                  color: foreground,
                  fontSize: fontSize.sp,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      TweenAnimationBuilder<Color?>(
                        duration: _duration,
                        tween: ColorTween(end: foreground),
                        builder: (_, color, _) =>
                            Icon(icon, size: 18.r, color: color),
                      ),
                      SizedBox(width: 6.r),
                    ],
                    Text(label),
                    AnimatedSize(
                      duration: _duration,
                      curve: Curves.easeOut,
                      child: selected
                          ? Padding(
                              padding: EdgeInsetsDirectional.only(start: 6.r),
                              child: Icon(
                                Icons.check_rounded,
                                size: 16.r,
                                color: AppColors.onAccent,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChipPalette {
  const _ChipPalette(this.background, this.border, this.foreground);

  factory _ChipPalette.of(AppInputTone tone) => switch (tone) {
    AppInputTone.dark => _ChipPalette(
      Colors.white.withValues(alpha: 0.04),
      AppColors.onSplashMuted.withValues(alpha: 0.35),
      AppColors.onSplash,
    ),
    AppInputTone.light => const _ChipPalette(
      AppColors.surface,
      AppColors.border,
      AppColors.text,
    ),
  };

  final Color background;
  final Color border;
  final Color foreground;
}
