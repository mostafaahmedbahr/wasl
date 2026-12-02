import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Gradient-filled app name.
class BrandName extends StatelessWidget {
  const BrandName({required this.name, this.letterSpacing = 0, super.key});

  final String name;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [AppColors.onSplash, AppColors.accent, AppColors.onSplash],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bounds),
      child: Text(
        name,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: context.screen.sp(46),
          fontWeight: FontWeight.w800,
          letterSpacing: letterSpacing,
          height: 1.1,
        ),
      ),
    );
  }
}
