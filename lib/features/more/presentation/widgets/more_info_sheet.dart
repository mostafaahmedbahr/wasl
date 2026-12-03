import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/features/more/presentation/more_strings.dart';

/// Opens a scrollable information sheet used by the about and privacy rows.
Future<void> showMoreInfoSheet(
  BuildContext context, {
  required String title,
  required String body,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _MoreInfoSheet(title: title, body: body),
  );
}

class _MoreInfoSheet extends StatelessWidget {
  const _MoreInfoSheet({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          screen.pagePadding,
          screen.scale(4),
          screen.pagePadding,
          screen.scale(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.onSurface,
                fontSize: screen.sp(19),
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: screen.scale(12)),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontSize: screen.sp(13.5),
                height: 1.65,
              ),
            ),
            SizedBox(height: screen.scale(20)),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(strings.moreClose),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
