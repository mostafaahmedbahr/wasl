import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import 'splash_ambient_glows.dart';

/// Deep emerald gradient canvas with the drifting ambient glows behind the content.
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
            Color(0xFF06110C),
            Color(0xFF0C2A1D),
            Color(0xFF05100B),
          ],
        ),
      ),
      child: Stack(
        children: [
          SplashAmbientGlows(progress: progress),
        ],
      ),
    );
  }
}
