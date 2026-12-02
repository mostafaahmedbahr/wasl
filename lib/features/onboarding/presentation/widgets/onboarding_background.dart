import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Dark branded canvas shared by every onboarding page.
class OnboardingBackground extends StatelessWidget {
  const OnboardingBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.splashTop,
            AppColors.splashMiddle,
            AppColors.splashBottom,
          ],
          stops: [0, 0.55, 1],
        ),
      ),
      child: ExcludeSemantics(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: screen.scale(-140),
              right: screen.scale(-90),
              child: _Glow(color: AppColors.accent, size: screen.scale(360)),
            ),
            Positioned(
              bottom: screen.scale(-160),
              left: screen.scale(-100),
              child: _Glow(color: AppColors.secondary, size: screen.scale(400)),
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
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.16), color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
