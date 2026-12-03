import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Light-theme error notice used above the active case step.
class CaseErrorBanner extends StatelessWidget {
  const CaseErrorBanner({required this.message, this.onDismiss, super.key});

  final String message;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: screen.scale(12)),
      padding: EdgeInsets.all(screen.scale(12)),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(screen.scale(14)),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: screen.scale(18),
            color: AppColors.error,
          ),
          SizedBox(width: screen.scale(8)),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: AppColors.text,
                fontSize: screen.sp(12),
                height: 1.45,
              ),
            ),
          ),
          if (onDismiss != null)
            IconButton(
              onPressed: onDismiss,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: BoxConstraints(
                minWidth: screen.scale(26),
                minHeight: screen.scale(26),
              ),
              icon: Icon(
                Icons.close_rounded,
                size: screen.scale(16),
                color: AppColors.muted,
              ),
            ),
        ],
      ),
    );
  }
}
