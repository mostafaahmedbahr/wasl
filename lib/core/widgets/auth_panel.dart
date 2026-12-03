import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';

/// Elevated dark surface that holds auth forms.
class AuthPanel extends StatelessWidget {
  const AuthPanel({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return Container(
      padding: EdgeInsets.all(screen.sp(18)),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1F15).withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(screen.scale(26)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: screen.scale(30),
            offset: Offset(0, screen.scale(14)),
          ),
        ],
      ),
      // ListTiles (checkbox and switch rows) need a Material ancestor below
      // the panel's decorated surface so their ink stays visible.
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}
