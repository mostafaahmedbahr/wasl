import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/in_kind_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Asks before an in-kind step (claim, release, receive, withdraw).
Future<bool> confirmInKindStep(
  BuildContext context,
  String message, {
  bool destructive = false,
}) async {
  final strings = context.stringsNow;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(strings.back),
        ),
        FilledButton(
          key: const ValueKey('in-kind-confirm'),
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: AppColors.error)
              : null,
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(strings.inKindConfirm),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
