import 'package:flutter/material.dart';

import '../theme/wasl_colors.dart';

/// Frosted panel used for authentication forms and confirmation states.
class AuthCard extends StatelessWidget {
  const AuthCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 26),
      decoration: BoxDecoration(
        color: const Color(0xF20B1D15),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: WaslColors.accent.withValues(alpha: 0.24)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99020A06),
            blurRadius: 44,
            offset: Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 3,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              gradient: const LinearGradient(
                colors: [WaslColors.secondary, WaslColors.accent],
              ),
            ),
          ),
          const SizedBox(height: 22),
          child,
        ],
      ),
    );
  }
}
