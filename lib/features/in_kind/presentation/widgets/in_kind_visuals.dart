import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/lang/in_kind_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_card.dart';

IconData inKindCategoryIcon(InKindCategory category) => switch (category) {
  InKindCategory.clothes => Icons.checkroom_rounded,
  InKindCategory.furniture => Icons.chair_rounded,
  InKindCategory.appliances => Icons.kitchen_rounded,
  InKindCategory.food => Icons.lunch_dining_rounded,
  InKindCategory.school => Icons.menu_book_rounded,
  InKindCategory.medical => Icons.medical_services_rounded,
  InKindCategory.toys => Icons.toys_rounded,
  InKindCategory.other => Icons.inventory_2_rounded,
};

Color inKindStageColor(InKindStage stage) => switch (stage) {
  InKindStage.open => AppColors.primary,
  InKindStage.claimed => AppColors.warning,
  InKindStage.received => AppColors.primary,
  InKindStage.cancelled || InKindStage.expired => AppColors.muted,
};

class InKindStageBadge extends StatelessWidget {
  const InKindStageBadge({required this.stage, super.key});

  final InKindStage stage;

  @override
  Widget build(BuildContext context) => AppBadge(
    label: context.strings.inKindStage(stage),
    color: inKindStageColor(stage),
  );
}

/// The offer's first photo, or its category icon when there is none or it
/// does not load.
class InKindThumbnail extends StatelessWidget {
  const InKindThumbnail({required this.offer, this.size, super.key});

  final InKindOffer offer;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final side = size ?? 64.r;
    final placeholder = ColoredBox(
      color: AppColors.surfaceMuted,
      child: Center(
        child: Icon(
          inKindCategoryIcon(offer.category),
          color: AppColors.primary,
          size: side * 0.45,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: SizedBox.square(
        dimension: side,
        child: offer.photos.isEmpty
            ? placeholder
            : Image.network(
                offer.photos.first.url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}
