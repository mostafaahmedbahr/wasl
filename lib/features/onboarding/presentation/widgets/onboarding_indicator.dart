import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Animated pagination dots for the onboarding pages.
class OnboardingIndicator extends StatelessWidget {
  const OnboardingIndicator({
    required this.index,
    required this.count,
    super.key,
  });

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (dotIndex) {
        final active = dotIndex == index;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.symmetric(horizontal: screen.scale(4)),
          width: active ? screen.scale(24) : screen.scale(7),
          height: screen.scale(7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: active
                ? AppColors.accent
                : Colors.white.withValues(alpha: 0.22),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.45),
                      blurRadius: screen.scale(10),
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }
}
