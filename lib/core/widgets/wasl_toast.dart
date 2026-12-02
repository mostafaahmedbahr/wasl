import 'package:flutter/material.dart';

import '../theme/wasl_colors.dart';

/// Short feedback banner used by the authentication flows.
///
/// Wraps [SnackBar] so success and error messages share one visual language
/// and can be shown from any listener without extra dependencies.
void showWaslToast(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;

  final color = isError ? WaslColors.authError : WaslColors.secondary;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
        backgroundColor: WaslColors.authSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: color.withValues(alpha: 0.45)),
        ),
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: color, fontSize: 13.5),
              ),
            ),
          ],
        ),
      ),
    );
}
