import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';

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
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (dotIndex) {
        final active = dotIndex == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 24 : 7,
          height: 7,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: active
                ? WaslColors.accent
                : Colors.white.withValues(alpha: 0.22),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: WaslColors.accent.withValues(alpha: 0.45),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }
}
