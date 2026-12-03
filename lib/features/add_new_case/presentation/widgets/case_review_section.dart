import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/add_new_case/presentation/add_case_strings.dart';

/// One titled block inside the final review step.
class CaseReviewSection extends StatelessWidget {
  const CaseReviewSection({
    required this.title,
    required this.icon,
    required this.children,
    this.onEdit,
    super.key,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screen.scale(14)),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(screen.scale(18)),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: screen.scale(30),
                height: screen.scale(30),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(screen.scale(9)),
                ),
                child: Icon(
                  icon,
                  size: screen.scale(16),
                  color: AppColors.primary,
                ),
              ),
              SizedBox(width: screen.scale(8)),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: screen.sp(13.5),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (onEdit != null)
                TextButton(
                  onPressed: onEdit,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.symmetric(
                      horizontal: screen.scale(6),
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    context.strings.addCaseChange,
                    style: TextStyle(
                      fontSize: screen.sp(11),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: screen.scale(10)),
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0)
              Padding(
                padding: EdgeInsets.symmetric(vertical: screen.scale(6)),
                child: Divider(
                  height: 1,
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.7,
                  ),
                ),
              ),
            children[index],
          ],
        ],
      ),
    );
  }
}

class CaseReviewRow extends StatelessWidget {
  const CaseReviewRow({
    required this.label,
    required this.value,
    this.icon,
    super.key,
  });

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: screen.scale(14), color: AppColors.muted),
          SizedBox(width: screen.scale(6)),
        ],
        SizedBox(
          width: screen.scale(118),
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: screen.sp(11.5),
              height: 1.45,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: AppColors.text,
              fontSize: screen.sp(12),
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
