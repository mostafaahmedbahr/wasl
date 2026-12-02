import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';

/// Eyebrow mark and skip action for the onboarding carousel.
class OnboardingHeader extends StatelessWidget {
  const OnboardingHeader({required this.onSkip, super.key});

  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final skipLabel = context.strings.onboardingSkip;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        children: [
          Text(
            'W A S L',
            style: TextStyle(
              color: WaslColors.accent.withValues(alpha: 0.75),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: onSkip,
            child: Text(
              skipLabel,
              style: const TextStyle(
                color: Color(0xFFD7E3D6),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
