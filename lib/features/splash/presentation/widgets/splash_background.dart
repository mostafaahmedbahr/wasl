import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'splash_ambient_glows.dart';

/// Deep emerald gradient canvas with drifting ambient glows behind the content.
class SplashBackground extends StatelessWidget {
  const SplashBackground({required this.progress, super.key});

  final double progress;

  @override
  Widget build(BuildContext context) {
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
      child: SplashAmbientGlows(progress: progress),
    );
  }
}
