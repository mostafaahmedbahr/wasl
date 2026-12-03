import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Selectable account-type card used on the first sign-up step.
class AuthAccountTypeCard extends StatelessWidget {
  const AuthAccountTypeCard({
    required this.title,
    required this.hint,
    required this.icon,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String title;
  final String hint;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(screen.scale(20)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.all(screen.scale(16)),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.accent.withValues(alpha: 0.12)
                  : Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(screen.scale(20)),
              border: Border.all(
                color: selected
                    ? AppColors.accent.withValues(alpha: 0.75)
                    : Colors.white.withValues(alpha: 0.1),
                width: selected ? 1.4 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: screen.scale(44),
                  height: screen.scale(44),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent.withValues(
                      alpha: selected ? 0.2 : 0.08,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: screen.scale(22),
                    color: AppColors.accent,
                  ),
                ),
                SizedBox(width: screen.scale(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: AppColors.onSplash,
                          fontSize: screen.sp(15.5),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: screen.sp(4)),
                      Text(
                        hint,
                        style: TextStyle(
                          color: AppColors.onSplashMuted.withValues(
                            alpha: 0.78,
                          ),
                          fontSize: screen.sp(12.5),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: screen.scale(8)),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  child: selected
                      ? Icon(
                          Icons.check_circle_rounded,
                          key: const ValueKey('selected'),
                          size: screen.scale(22),
                          color: AppColors.accent,
                        )
                      : Icon(
                          Icons.radio_button_unchecked_rounded,
                          key: const ValueKey('unselected'),
                          size: screen.scale(22),
                          color: AppColors.onSplashMuted.withValues(
                            alpha: 0.35,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
