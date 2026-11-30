import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';

/// Dark branded canvas shared by all onboarding slides.
class OnboardingBackground extends StatelessWidget {
  const OnboardingBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF05100B), Color(0xFF0B2519), Color(0xFF06130D)],
        ),
      ),
      child: ExcludeSemantics(
        child: Stack(
          children: [
            Positioned(
              top: -140,
              right: -90,
              child: _Glow(color: WaslColors.accent, size: 360),
            ),
            Positioned(
              bottom: -160,
              left: -100,
              child: _Glow(color: WaslColors.secondary, size: 400),
            ),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: 0.16), color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}
