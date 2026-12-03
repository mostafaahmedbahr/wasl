import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Account-status callout for charity profiles.
class ProfileStatusNotice extends StatelessWidget {
  const ProfileStatusNotice({
    required this.title,
    required this.body,
    this.approved = false,
    super.key,
  });

  final String title;
  final String body;
  final bool approved;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final color = approved ? colorScheme.primary : AppColors.accent;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screen.scale(14)),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(screen.scale(18)),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            approved ? Icons.verified_rounded : Icons.hourglass_top_rounded,
            size: screen.scale(18),
            color: color,
          ),
          SizedBox(width: screen.scale(9)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontSize: screen.sp(13),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: screen.scale(4)),
                Text(
                  body,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: screen.sp(12),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
