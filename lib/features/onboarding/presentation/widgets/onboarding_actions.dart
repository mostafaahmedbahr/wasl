import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Back / next (or get-started) actions for the carousel.
class OnboardingActions extends StatelessWidget {
  const OnboardingActions({
    required this.canGoBack,
    required this.isLast,
    required this.onBack,
    required this.onAdvance,
    required this.onFinish,
    super.key,
  });

  final bool canGoBack;
  final bool isLast;
  final VoidCallback onBack;
  final VoidCallback onAdvance;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        screen.pagePadding,
        screen.sp(14),
        screen.pagePadding,
        screen.sp(20),
      ),
      child: Row(
        children: [
          if (canGoBack)
            OutlinedButton(
              onPressed: onBack,
              style: OutlinedButton.styleFrom(
                minimumSize: Size(screen.scale(96), screen.scale(54)),
                foregroundColor: AppColors.onSplash,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
              ),
              child: Text(strings.back),
            ),
          const Spacer(),
          FilledButton(
            onPressed: isLast ? onFinish : onAdvance,
            style: FilledButton.styleFrom(
              minimumSize: Size(screen.scale(148), screen.scale(54)),
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.onAccent,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                isLast ? strings.onboardingGetStarted : strings.onboardingNext,
                key: ValueKey(isLast),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
