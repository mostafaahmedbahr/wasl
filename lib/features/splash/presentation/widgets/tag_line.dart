import 'package:flutter/material.dart';
import 'package:wasl/features/splash/presentation/widgets/splash_motion.dart';

class Tagline extends StatelessWidget {
  const Tagline({super.key, required this.text, required this.scale});

  final String text;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SplashGoldRule(width: 18 * scale),
        SizedBox(width: 10 * scale),
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFFDDE9DA).withValues(alpha: 0.82),
            fontSize: 14 * scale,
            letterSpacing: 0.4,
          ),
        ),
        SizedBox(width: 10 * scale),
        SplashGoldRule(width: 18 * scale),
      ],
    );
  }
}