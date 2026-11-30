import 'package:flutter/material.dart';

import '../theme/wasl_colors.dart';

/// Soft branded gradient used behind full-screen auth and home surfaces.
class WaslBackground extends StatelessWidget {
  const WaslBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: isDark
              ? const [Color(0xFF111713), Color(0xFF1B241E), Color(0xFF121A15)]
              : const [
                  WaslColors.background,
                  Color(0xFFF0F4E8),
                  Color(0xFFFBF8EE),
                ],
        ),
      ),
      child: child,
    );
  }
}
