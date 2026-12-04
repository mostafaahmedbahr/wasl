import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/donations_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/money_format.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/features/donations/data/models/donation.dart';
import 'package:wasl/features/donations/data/repos/donations_repository.dart';

/// Asks before confirming [donation]; resolves to `true` on confirm.
Future<bool> askConfirmDonation(BuildContext context, Donation donation) async {
  final strings = context.stringsNow;
  final amount = strings.donationAmount(
    formatMoney(donation.amount),
    donation.currency,
  );
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(strings.donationConfirmTitle),
      content: Text(strings.donationConfirmBody(amount, donation.caseLabel)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(strings.donationCancel),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          icon: const Icon(Icons.verified_rounded),
          label: Text(strings.donationConfirm),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Asks for the reason before rejecting; resolves to the trimmed reason, or
/// `null` when the sheet was dismissed.
Future<String?> askRejectReason(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (_) => const _RejectReasonSheet(),
  );
}

class _RejectReasonSheet extends StatefulWidget {
  const _RejectReasonSheet();

  @override
  State<_RejectReasonSheet> createState() => _RejectReasonSheetState();
}

/// Stateful only to own the text controller and the form key.
class _RejectReasonSheetState extends State<_RejectReasonSheet> {
  final TextEditingController _reason = TextEditingController();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_reason.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        18.r,
        0,
        18.r,
        18.r + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.donationRejectTitle,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 17.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 6.r),
            Text(
              strings.donationRejectBody,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12.5.sp,
                height: 1.5,
              ),
            ),
            SizedBox(height: 14.r),
            AppTextField(
              key: const ValueKey('donation-reject-reason'),
              tone: AppInputTone.light,
              controller: _reason,
              label: strings.donationRejectHint,
              prefixIcon: Icons.edit_note_rounded,
              maxLines: 4,
              minLines: 2,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => DonationRejectReason.isValid(value ?? '')
                  ? null
                  : strings.donationRejectReasonInvalid(
                      DonationRejectReason.minLength,
                      DonationRejectReason.maxLength,
                    ),
            ),
            SizedBox(height: 14.r),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
                padding: EdgeInsets.symmetric(vertical: 12.r),
              ),
              onPressed: _submit,
              icon: const Icon(Icons.block_rounded),
              label: Text(strings.donationReject),
            ),
          ],
        ),
      ),
    );
  }
}
