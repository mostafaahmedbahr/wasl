import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';

/// Titled, bordered card used to group rows on account-style screens.
class SectionCard extends StatelessWidget {
  const SectionCard({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: screen.scale(4),
            bottom: screen.scale(8),
          ),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: screen.sp(13.5),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(screen.scale(20)),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Column(
            children: [
              for (var index = 0; index < children.length; index++) ...[
                if (index > 0)
                  Divider(
                    height: 1,
                    indent: screen.scale(56),
                    color: colorScheme.outlineVariant.withValues(alpha: 0.7),
                  ),
                children[index],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
