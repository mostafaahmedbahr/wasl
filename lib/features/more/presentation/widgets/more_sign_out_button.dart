import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    final strings = context.strings;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        if (errorCode != null) ...[
          SettingsErrorNotice(message: strings.authError(errorCode)),
          SizedBox(height: 12.r),
        ],
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: isSigningOut ? null : () => _confirm(context, callback),
            style: OutlinedButton.styleFrom(
              minimumSize: Size.fromHeight(52.r),
              foregroundColor: colorScheme.error,
              side: BorderSide(
                color: colorScheme.error.withValues(alpha: 0.45),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              textStyle: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            icon: isSigningOut
                ? SizedBox(
                    width: 17.r,
                    height: 17.r,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.error,
                    ),
                  )
                : Icon(Icons.logout_rounded, size: 18.r),
            label: Text(strings.moreSignOut),
          ),
        ),
        SizedBox(height: 8.r),
        Text(
          strings.moreSignOutHint,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 11.5.sp,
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
