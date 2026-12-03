import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// White, bordered card that groups one stage of the case form.
class CaseFormCard extends StatelessWidget {
  const CaseFormCard({
    required this.title,
    required this.children,
    this.subtitle,
    this.icon,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screen.scale(16)),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(screen.scale(22)),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: AppColors.text.withValues(alpha: 0.04),
            blurRadius: screen.scale(18),
            offset: Offset(0, screen.scale(8)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon != null) ...[
                Container(
                  width: screen.scale(38),
                  height: screen.scale(38),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(screen.scale(12)),
                  ),
                  child: Icon(
                    icon,
                    size: screen.scale(20),
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(width: screen.scale(10)),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: screen.sp(16),
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: screen.scale(3)),
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: screen.sp(12),
                          height: 1.45,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: screen.scale(16)),
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0) SizedBox(height: screen.scale(12)),
            children[index],
          ],
        ],
      ),
    );
  }
}

/// Small gold-accented heading used inside a card.
class CaseSubsectionTitle extends StatelessWidget {
  const CaseSubsectionTitle(this.text, {this.trailing, super.key});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return Padding(
      padding: EdgeInsets.only(top: screen.scale(4), bottom: screen.scale(2)),
      child: Row(
        children: [
          Container(
            width: screen.scale(3),
            height: screen.scale(14),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(screen.scale(2)),
            ),
          ),
          SizedBox(width: screen.scale(8)),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.text,
                fontSize: screen.sp(13.5),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Two fields side by side on wide layouts, stacked on phones.
class CaseResponsiveRow extends StatelessWidget {
  const CaseResponsiveRow({
    required this.first,
    required this.second,
    super.key,
  });

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 560) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: first),
              SizedBox(width: screen.scale(12)),
              Expanded(child: second),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            first,
            SizedBox(height: screen.scale(12)),
            second,
          ],
        );
      },
    );
  }
}
