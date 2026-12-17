import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/lang/in_kind_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';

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

/// Asks before a claim, with who will collect it (INK-10), filled from
/// [initial] (the charity's last claim). Null when cancelled.
Future<InKindClaimDetails?> askInKindClaimDetails(
  BuildContext context, {
  InKindClaimDetails? initial,
}) => showDialog<InKindClaimDetails>(
  context: context,
  builder: (_) => _ClaimDialog(initial: initial),
);

class _ClaimDialog extends StatefulWidget {
  const _ClaimDialog({this.initial});

  final InKindClaimDetails? initial;

  @override
  State<_ClaimDialog> createState() => _ClaimDialogState();
}

class _ClaimDialogState extends State<_ClaimDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.initial?.contactName ?? '',
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_form.currentState?.validate() ?? false)) return;
    Navigator.of(
      context,
    ).pop(InKindClaimDetails(contactName: _name.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return AlertDialog(
      scrollable: true,
      title: Text(strings.inKindClaim),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.inKindClaimConfirm),
            const SizedBox(height: 14),
            AppTextField(
              key: const ValueKey('in-kind-claim-name'),
              tone: AppInputTone.light,
              controller: _name,
              label: strings.inKindClaimContactName,
              prefixIcon: Icons.person_outline_rounded,
              validator: (v) => (v ?? '').trim().length > 120
                  ? strings.inKindMaxLength(120)
                  : null,
            ),
            const SizedBox(height: 8),
            Text(
              strings.inKindClaimShareNote,
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.back),
        ),
        FilledButton(
          key: const ValueKey('in-kind-confirm'),
          onPressed: _submit,
          child: Text(strings.inKindConfirm),
        ),
      ],
    );
  }
}
