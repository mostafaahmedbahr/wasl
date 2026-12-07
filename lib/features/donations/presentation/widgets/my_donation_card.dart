import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/donations_strings.dart';
import 'package:wasl/core/lang/public_cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/utils/money_format.dart';
import 'package:wasl/core/donations/data/models/donation.dart';

/// One of the donor's donations: amount, case, date, status, the reason
/// when the charity rejected it, and a thank-you once the aid reached the
/// family.
class MyDonationCard extends StatelessWidget {
  const MyDonationCard({
    required this.donation,
    this.caseDelivered = false,
    super.key,
  });

  final Donation donation;

  /// The case was closed as completed: the aid reached the family.
  final bool caseDelivered;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final (label, color, icon) = _status(strings);

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, color: color, size: 21.r),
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
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (donation.caseLabel.isNotEmpty)
                      Text(
                        donation.caseLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12.sp,
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.r,
                      vertical: 4.r,
                    ),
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
                  ),
                  if (donation.createdAt != null) ...[
                    SizedBox(height: 4.r),
                    Text(
                      formatDisplayDate(donation.createdAt),
                      style: TextStyle(color: AppColors.muted, fontSize: 11.sp),
                    ),
                  ],
                ],
              ),
            ],
          ),
          if (caseDelivered &&
              donation.status == DonationStatus.confirmed) ...[
            SizedBox(height: 10.r),
            Container(
              key: const ValueKey('donation-case-delivered'),
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.task_alt_rounded,
                    color: AppColors.primary,
                    size: 18.r,
                  ),
                  SizedBox(width: 8.r),
                  Expanded(
                    child: Text(
                      strings.myDonationsCaseDelivered,
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (donation.rejectReason != null) ...[
            SizedBox(height: 10.r),
            Container(
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                '${strings.donationRejectReasonLabel}: ${donation.rejectReason}',
                style: TextStyle(color: AppColors.text, fontSize: 12.5.sp),
              ),
            ),
          ],
        ],
      ),
    );
  }

  (String, Color, IconData) _status(AppStrings strings) =>
      switch (donation.status) {
        DonationStatus.pendingReview => (
          strings.myDonationsPending,
          AppColors.warning,
          Icons.hourglass_top_rounded,
        ),
        DonationStatus.confirmed => (
          strings.myDonationsConfirmed,
          AppColors.primary,
          Icons.verified_rounded,
        ),
        DonationStatus.rejected => (
          strings.myDonationsRejected,
          AppColors.error,
          Icons.block_rounded,
        ),
        DonationStatus.cancelled => (
          strings.myDonationsCancelled,
          AppColors.muted,
          Icons.remove_circle_outline_rounded,
        ),
      };
}
