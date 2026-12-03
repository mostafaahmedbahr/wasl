import 'package:flutter/material.dart';

import 'package:wasl/core/theme/app_colors.dart';

/// Deep emerald canvas with the same ambient light language as the splash.
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.splashTop,
                AppColors.splashMiddle,
                AppColors.splashBottom,
              ],
              stops: [0, 0.52, 1],
            ),
          ),
        ),
        Positioned(
          top: -140,
          right: -90,
          child: _Glow(
            size: 340,
            color: AppColors.accent.withValues(alpha: 0.14),
          ),
        ),
        Positioned(
          bottom: -120,
          left: -110,
          child: _Glow(
            size: 320,
            color: AppColors.primary.withValues(alpha: 0.4),
          ),
        ),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      ),
    );
  }
}
