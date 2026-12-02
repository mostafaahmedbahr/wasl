import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';

class BrandName extends StatelessWidget {
  const BrandName({
    super.key,
    required this.name,
    required this.scale,
    required this.letterSpacing,
  });

  final String name;
  final double scale;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Color(0xFFFFF7E4), WaslColors.accent, Color(0xFFFFF7E4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bounds),
      child: Text(
        name,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: 46 * scale,
          fontWeight: FontWeight.w800,
          letterSpacing: letterSpacing,
          height: 1.1,
        ),
      ),
    );
  }
}

