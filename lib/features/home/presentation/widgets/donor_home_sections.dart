import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/core/cases/presentation/widgets/funding_progress.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/donations_strings.dart';
import 'package:wasl/core/lang/donor_home_strings.dart';
import 'package:wasl/core/lang/public_cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/utils/money_format.dart';
import 'package:wasl/features/home/data/models/donor_home_data.dart';
import 'package:wasl/features/public_cases/presentation/views/public_case_details_view.dart';

/// The body of the donor's home: donations waiting for review, the cases
/// they supported with live progress, and the latest decisions.
class DonorHomeSections extends StatelessWidget {
  const DonorHomeSections({
    required this.user,
    required this.data,
    required this.onBrowse,
    required this.onSeeAll,
    super.key,
  });

  final AppUser user;
  final DonorHomeData data;
  final VoidCallback onBrowse;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final pending = data.pending;
    final supported = data.supportedCaseIds;
    final decided = data.decided;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pending.isNotEmpty) ...[
          _Card(
            key: const ValueKey('home-pending'),
            title: strings.donorHomePendingTitle,
            icon: Icons.hourglass_top_rounded,
            iconColor: AppColors.warning,
            children: [
              Text(
                strings.donorHomePendingHint,
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12.sp,
                  height: 1.5,
                ),
              ),
              for (final donation in pending) _DonationRow(donation: donation),
            ],
          ),
          SizedBox(height: 14.r),
        ],
        if (supported.isNotEmpty) ...[
          _SectionTitle(strings.donorHomeSupportedTitle),
          for (final caseId in supported)
            _SupportedCase(
              key: ValueKey('home-case-$caseId'),
              user: user,
              caseId: caseId,
              item: data.cases[caseId],
              title: data.donations
                  .firstWhere((d) => d.caseId == caseId)
                  .caseLabel,
              share: data.confirmedFor(caseId),
            ),
          SizedBox(height: 14.r),
        ],
        if (decided.isNotEmpty) ...[
          _Card(
            title: strings.donorHomeRecentTitle,
            icon: Icons.notifications_active_outlined,
            iconColor: AppColors.primary,
            children: [
              for (final donation in decided) _DonationRow(donation: donation),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  key: const ValueKey('home-see-all'),
                  onPressed: onSeeAll,
                  child: Text(strings.donorHomeSeeAll),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.r),
        ],
        OutlinedButton.icon(
          onPressed: onBrowse,
          icon: const Icon(Icons.search_rounded),
          label: Text(strings.donorHomeBrowse),
        ),
      ],
    );
  }
}

/// No donations yet: what to do, and a way to the cases.
class DonorHomeEmpty extends StatelessWidget {
  const DonorHomeEmpty({required this.onBrowse, super.key});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return _Card(
      title: strings.donorHomeEmptyTitle,
      icon: Icons.favorite_border_rounded,
      iconColor: AppColors.primary,
      children: [
        Text(
          strings.donorHomeEmptyBody,
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 13.sp,
            height: 1.5,
          ),
        ),
        SizedBox(height: 12.r),
        FilledButton.icon(
          key: const ValueKey('home-browse'),
          onPressed: onBrowse,
          icon: const Icon(Icons.search_rounded),
          label: Text(strings.donorHomeBrowse),
        ),
      ],
    );
  }
}

class DonorHomeMessage extends StatelessWidget {
  const DonorHomeMessage({required this.icon, required this.text, super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24.r),
      child: Column(
        children: [
          Icon(icon, size: 44.r, color: AppColors.muted),
          SizedBox(height: 10.r),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 13.sp),
          ),
        ],
      ),
    );
  }
}

class _SupportedCase extends StatelessWidget {
  const _SupportedCase({
    required this.user,
    required this.caseId,
    required this.item,
    required this.title,
    required this.share,
    super.key,
  });

  final AppUser user;
  final String caseId;

  /// `null` until the live read arrives.
  final PublicCaseItem? item;
  final String title;
  final num share;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final item = this.item;
    final tag = item == null
        ? null
        : item.publicCase.isCompleted
        ? (strings.donorHomeCaseDelivered, AppColors.primary)
        : item.publicCase.isClosed
        ? (strings.donorHomeCaseClosed, AppColors.muted)
        : item.isFunded
        ? (strings.donorHomeCaseFunded, AppColors.primary)
        : !item.publicCase.isPublished
        ? (strings.donorHomeCasePaused, AppColors.warning)
        : null;

    return Padding(
      padding: EdgeInsets.only(bottom: 10.r),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(18.r),
          onTap: () => Navigator.of(context).push(
            PublicCaseDetailsView.route(
              caseId: caseId,
              user: user,
              initial: item,
            ),
          ),
          child: Container(
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item?.publicCase.title ?? title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (tag != null) _Tag(text: tag.$1, color: tag.$2),
                  ],
                ),
                if (item != null && item.publicCase.orgName.isNotEmpty)
                  Text(
                    item.publicCase.orgName,
                    style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
                  ),
                if (item != null) ...[
                  SizedBox(height: 10.r),
                  FundingProgress(item: item),
                ],
                if (share > 0) ...[
                  SizedBox(height: 8.r),
                  Text(
                    strings.donorHomeYourShare(formatMoney(share)),
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DonationRow extends StatelessWidget {
  const _DonationRow({required this.donation});

  final Donation donation;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final (label, color, icon) = _status(strings, donation.status);
    return Padding(
      padding: EdgeInsets.only(top: 10.r),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20.r),
          SizedBox(width: 8.r),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  donation.caseLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${strings.donationAmount(formatMoney(donation.amount), donation.currency)} · ${formatDisplayDate(donation.createdAt)}',
                  style: TextStyle(color: AppColors.muted, fontSize: 11.5.sp),
                ),
                if (donation.status == DonationStatus.rejected &&
                    (donation.rejectReason ?? '').isNotEmpty)
                  Text(
                    donation.rejectReason!,
                    style: TextStyle(color: AppColors.error, fontSize: 11.5.sp),
                  ),
              ],
            ),
          ),
          _Tag(text: label, color: color),
        ],
      ),
    );
  }

  static (String, Color, IconData) _status(
    AppStrings strings,
    DonationStatus status,
  ) => switch (status) {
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

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.children,
    super.key,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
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
              Icon(icon, color: iconColor, size: 20.r),
              SizedBox(width: 8.r),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.r),
          ...children,
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.r),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.text,
          fontSize: 15.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 3.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
