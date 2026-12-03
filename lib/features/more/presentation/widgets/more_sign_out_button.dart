import 'package:flutter/material.dart';

import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/widgets/settings_tiles.dart';
import 'package:wasl/features/more/presentation/more_strings.dart';

/// Confirmed sign-out action with an inline failure notice.
class MoreSignOutButton extends StatelessWidget {
  const MoreSignOutButton({
    required this.onSignOut,
    this.isSigningOut = false,
    this.errorCode,
    super.key,
  });

  final VoidCallback? onSignOut;
  final bool isSigningOut;
  final String? errorCode;

  @override
  Widget build(BuildContext context) {
    final callback = onSignOut;
    if (callback == null) return const SizedBox.shrink();

    final screen = context.screen;
    final strings = context.strings;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        if (errorCode != null) ...[
          SettingsErrorNotice(message: strings.authError(errorCode)),
          SizedBox(height: screen.scale(12)),
        ],
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: isSigningOut ? null : () => _confirm(context, callback),
            style: OutlinedButton.styleFrom(
              minimumSize: Size.fromHeight(screen.scale(52)),
              foregroundColor: colorScheme.error,
              side: BorderSide(
                color: colorScheme.error.withValues(alpha: 0.45),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screen.scale(16)),
              ),
              textStyle: TextStyle(
                fontSize: screen.sp(14),
                fontWeight: FontWeight.w700,
              ),
            ),
            icon: isSigningOut
                ? SizedBox(
                    width: screen.scale(17),
                    height: screen.scale(17),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.error,
                    ),
                  )
                : Icon(Icons.logout_rounded, size: screen.scale(18)),
            label: Text(strings.moreSignOut),
          ),
        ),
        SizedBox(height: screen.scale(8)),
        Text(
          strings.moreSignOutHint,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: screen.sp(11.5),
          ),
        ),
      ],
    );
  }

  Future<void> _confirm(BuildContext context, VoidCallback onSignOut) async {
    final strings = context.stringsNow;
    final colorScheme = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.moreSignOutConfirmTitle),
        content: Text(strings.moreSignOutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.moreCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
              minimumSize: const Size(0, 42),
            ),
            child: Text(strings.moreSignOut),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) onSignOut();
  }
}
