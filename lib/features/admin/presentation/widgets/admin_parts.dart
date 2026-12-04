import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/admin_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/features/admin/presentation/view_model/states/admin_list_state.dart';

/// Status colours used across the admin screens.
abstract final class AdminColors {
  static const Color pending = AppColors.warning;
  static const Color approved = AppColors.primary;
  static const Color rejected = AppColors.error;
  static const Color neutral = AppColors.muted;
}

/// Asks before a destructive admin action; resolves to `true` on confirm.
Future<bool> confirmAdminAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(dialogContext.strings.adminCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Shows an [AdminNotice] as a toast.
void showAdminNotice(BuildContext context, AdminNotice notice) {
  final strings = context.stringsNow;
  final message = switch (notice.kind) {
    AdminNoticeKind.charityApproved => strings.adminCharityApprovedToast(
      notice.subject,
    ),
    AdminNoticeKind.charityRejected => strings.adminCharityRejectedToast(
      notice.subject,
    ),
    AdminNoticeKind.userSuspended => strings.adminUserSuspendedToast(
      notice.subject,
    ),
    AdminNoticeKind.userReactivated => strings.adminUserReactivatedToast(
      notice.subject,
    ),
    AdminNoticeKind.updateFailed => strings.adminError(notice.errorCode),
  };
  if (notice.isError) {
    AppToast.error(context, message: message);
  } else {
    AppToast.show(context, message: message);
  }
}
