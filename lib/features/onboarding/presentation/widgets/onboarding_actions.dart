import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';

/// Back / next (or get-started) actions for the onboarding carousel.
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
  final VoidCallback? onBack;
  final VoidCallback onAdvance;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final primaryLabel = isLast
        ? context.strings.onboardingGetStarted
        : context.strings.onboardingNext;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 26),
      child: Row(
        children: [
          if (canGoBack)
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(96, 54),
                side: BorderSide(
                  color: Colors.white.withValues(alpha: 0.28),
                ),
                foregroundColor: const Color(0xFFFFF7E4),
              ),
              onPressed: onBack,
              child: Text(context.strings.back),
            ),
          const Spacer(),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(140, 54),
              backgroundColor: WaslColors.accent,
              foregroundColor: const Color(0xFF0A1C12),
            ),
            onPressed: isLast ? onFinish : onAdvance,
            child: Text(primaryLabel),
          ),
        ],
      ),
    );
  }
}
