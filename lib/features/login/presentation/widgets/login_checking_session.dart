import 'package:flutter/material.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Placeholder shown while an existing Firebase session is restored.
class LoginCheckingSession extends StatelessWidget {
  const LoginCheckingSession({super.key});

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return SizedBox(
      height: screen.scale(280),
      child: Center(
        child: CircularProgressIndicator(
          color: AppColors.accent,
          strokeWidth: 2.4,
          constraints: BoxConstraints(
            minWidth: screen.scale(24),
            minHeight: screen.scale(24),
          ),
        ),
      ),
    );
  }
}
