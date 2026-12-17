import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/catalog/egypt_locations.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/lang/in_kind_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_card.dart';
import 'package:wasl/features/in_kind/presentation/widgets/in_kind_visuals.dart';

/// One offer in a list: photo, title, type and condition, place, status.
/// [footer] holds the list's own action (for example "withdraw").
class InKindOfferCard extends StatelessWidget {
  const InKindOfferCard({
    required this.offer,
    required this.now,
    this.onTap,
    this.footer,
    this.showClaimer = true,
    super.key,
  });

  final InKindOffer offer;
  final DateTime now;
  final VoidCallback? onTap;
  final Widget? footer;

  /// Names the charity holding the claim (the donor's list).
  final bool showClaimer;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    final stage = offer.stageAt(now);
    final place = [
      EgyptLocations.city(offer.governorate, offer.area)?.label(isArabic),
      EgyptLocations.governorate(offer.governorate)?.label(isArabic),
    ].whereType<String>().join(isArabic ? '، ' : ', ');
    final claimer = offer.claimedOrgName;
    final muted = TextStyle(color: AppColors.muted, fontSize: 12.sp);

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InKindThumbnail(offer: offer),
              SizedBox(width: 12.r),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3.r),
                    Text(
                      '${strings.inKindCategory(offer.category)} · '
                      '${strings.inKindCondition(offer.condition)}',
                      style: muted,
                    ),
                    if (place.isNotEmpty) Text(place, style: muted),
                    if (offer.quantity.isNotEmpty)
                      Text(
                        offer.quantity,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10.r),
          Row(
            children: [
              InKindStageBadge(stage: stage),
              SizedBox(width: 8.r),
              Expanded(
                child: Text(
                  showClaimer &&
                          claimer != null &&
                          (stage == InKindStage.claimed ||
                              stage == InKindStage.received)
                      ? (stage == InKindStage.received
                            ? strings.inKindReceivedBy(claimer)
                            : strings.inKindClaimedBy(claimer))
                      : (stage == InKindStage.open
                            ? strings.inKindExpiresOn(offer.expiresAt)
                            : strings.inKindPostedOn(offer.createdAt)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(color: AppColors.muted, fontSize: 11.5.sp),
                ),
              ),
            ],
          ),
          if (footer != null) ...[SizedBox(height: 10.r), footer!],
        ],
      ),
    );
  }
}
