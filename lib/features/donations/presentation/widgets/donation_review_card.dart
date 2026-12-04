import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/donations_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/utils/money_format.dart';
import 'package:wasl/features/donations/data/models/donation.dart';

/// One donation in the review list: amount, case, donor, dates, the receipt
/// and — while it is pending — the confirm / reject buttons.
class DonationReviewCard extends StatelessWidget {
  const DonationReviewCard({
    required this.donation,
    required this.busy,
    required this.onViewReceipt,
    required this.onOpenCase,
    this.onConfirm,
    this.onReject,
    super.key,
  });

  final Donation donation;

  /// A decision for this donation is being saved.
  final bool busy;
  final VoidCallback onViewReceipt;
  final VoidCallback onOpenCase;
  final VoidCallback? onConfirm;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final tone = _toneOf(donation.status);

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.text.withValues(alpha: 0.04),
            blurRadius: 12.r,
            offset: Offset(0, 4.r),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42.r,
                height: 42.r,
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(13.r),
                ),
                child: Icon(
                  Icons.volunteer_activism_rounded,
                  color: tone,
                  size: 22.r,
                ),
              ),
              SizedBox(width: 10.r),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.donationAmount(
                        formatMoney(donation.amount),
                        donation.currency,
                      ),
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2.r),
                    Text(
                      donation.donorName.isEmpty
                          ? strings.donationAnonymous
                          : donation.donorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 12.5.sp,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusChip(label: _statusLabel(strings), color: tone),
            ],
          ),
          SizedBox(height: 12.r),
          _InfoRow(
            icon: Icons.folder_shared_outlined,
            label: strings.donationCase,
            value: donation.caseLabel.isEmpty ? '—' : donation.caseLabel,
            onTap: donation.caseId.isEmpty ? null : onOpenCase,
            actionLabel: strings.donationOpenCase,
          ),
          if (donation.createdAt != null)
            _InfoRow(
              icon: Icons.schedule_rounded,
              label: strings.donationSentOn,
              value: formatDisplayDate(donation.createdAt),
            ),
          if (donation.reviewedAt != null && !donation.isPending)
            _InfoRow(
              icon: Icons.fact_check_outlined,
              label: strings.donationReviewedOn,
              value: formatDisplayDate(donation.reviewedAt),
            ),
          if (donation.note != null)
            _NoteBox(
              label: strings.donationDonorNote,
              text: donation.note!,
              color: AppColors.primary,
            ),
          if (donation.rejectReason != null)
            _NoteBox(
              label: strings.donationRejectReasonLabel,
              text: donation.rejectReason!,
              color: AppColors.error,
            ),
          SizedBox(height: 10.r),
          OutlinedButton.icon(
            onPressed: donation.hasProof ? onViewReceipt : null,
            icon: const Icon(Icons.receipt_long_rounded),
            label: Text(
              donation.hasProof
                  ? strings.donationViewReceipt
                  : strings.donationNoReceipt,
            ),
          ),
          if (donation.isPending) ...[
            SizedBox(height: 8.r),
            busy
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.r),
                    child: const Center(
                      child: SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  )
                : Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: BorderSide(
                              color: AppColors.error.withValues(alpha: 0.5),
                            ),
                          ),
                          onPressed: onReject,
                          icon: const Icon(Icons.block_rounded),
                          label: Text(strings.donationReject),
                        ),
                      ),
                      SizedBox(width: 8.r),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: onConfirm,
                          icon: const Icon(Icons.verified_rounded),
                          label: Text(strings.donationConfirm),
                        ),
                      ),
                    ],
                  ),
          ],
        ],
      ),
    );
  }

  String _statusLabel(AppStrings strings) => switch (donation.status) {
    DonationStatus.pendingReview => strings.donationTabPending,
    DonationStatus.confirmed => strings.donationTabConfirmed,
    DonationStatus.rejected => strings.donationTabRejected,
    DonationStatus.cancelled => strings.donationStatusCancelled,
  };

  static Color _toneOf(DonationStatus status) => switch (status) {
    DonationStatus.pendingReview => AppColors.warning,
    DonationStatus.confirmed => AppColors.primary,
    DonationStatus.rejected => AppColors.error,
    DonationStatus.cancelled => AppColors.muted,
  };
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 5.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.actionLabel,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.r),
      child: Row(
        children: [
          Icon(icon, size: 16.r, color: AppColors.muted),
          SizedBox(width: 6.r),
          Text(
            '$label: ',
            style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (onTap != null && actionLabel != null)
            TextButton(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.symmetric(horizontal: 8.r),
              ),
              onPressed: onTap,
              child: Text(actionLabel!, style: TextStyle(fontSize: 12.sp)),
            ),
        ],
      ),
    );
  }
}

class _NoteBox extends StatelessWidget {
  const _NoteBox({
    required this.label,
    required this.text,
    required this.color,
  });

  final String label;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 8.r),
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 3.r),
          Text(
            text,
            style: TextStyle(color: AppColors.text, fontSize: 12.5.sp),
          ),
        ],
      ),
    );
  }
}
