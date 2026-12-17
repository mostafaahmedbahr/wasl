import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/lang/in_kind_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Up to [InKindOffer.maxPhotos] previews with a remove button each, and an
/// "add photo" tile while there is room.
class InKindPhotosField extends StatelessWidget {
  const InKindPhotosField({
    required this.photos,
    required this.canAdd,
    required this.isPicking,
    required this.onAdd,
    required this.onRemove,
    this.enabled = true,
    super.key,
  });

  /// False when this build cannot upload photos (Cloudinary not set up).
  final bool enabled;

  final List<Uint8List> photos;
  final bool canAdd;
  final bool isPicking;
  final VoidCallback onAdd;
  final ValueChanged<int>? onRemove;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final side = 76.r;

    Widget frame(Widget child) => ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: SizedBox.square(dimension: side, child: child),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.inKindPhotos,
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 4.r),
        Text(
          enabled
              ? strings.inKindPhotosHint(InKindOffer.maxPhotos)
              : strings.inKindPhotosUnavailable,
          key: enabled ? null : const ValueKey('in-kind-photos-off'),
          style: TextStyle(
            color: enabled ? AppColors.muted : AppColors.warning,
            fontSize: 11.5.sp,
          ),
        ),
        if (enabled) ...[SizedBox(height: 8.r), _grid(context, frame, side)],
      ],
    );
  }

  Widget _grid(
    BuildContext context,
    Widget Function(Widget) frame,
    double side,
  ) {
    final strings = context.strings;
    return Wrap(
      spacing: 8.r,
      runSpacing: 8.r,
      children: [
        for (var i = 0; i < photos.length; i++)
          Stack(
            children: [
              frame(
                Image.memory(
                  photos[i],
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.image_not_supported_outlined),
                ),
              ),
              PositionedDirectional(
                top: 2,
                end: 2,
                child: Material(
                  color: Colors.black54,
                  shape: const CircleBorder(),
                  child: InkWell(
                    key: ValueKey('in-kind-photo-remove-$i'),
                    customBorder: const CircleBorder(),
                    onTap: onRemove == null ? null : () => onRemove!(i),
                    child: Padding(
                      padding: EdgeInsets.all(3.r),
                      child: Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 15.r,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        if (canAdd)
          Semantics(
            button: true,
            label: strings.inKindAddPhoto,
            child: InkWell(
              key: const ValueKey('in-kind-add-photo'),
              borderRadius: BorderRadius.circular(12.r),
              onTap: isPicking ? null : onAdd,
              child: Container(
                width: side,
                height: side,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: AppColors.border),
                ),
                child: isPicking
                    ? const Center(
                        child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : Icon(
                        Icons.add_a_photo_outlined,
                        color: AppColors.primary,
                        size: 24.r,
                      ),
              ),
            ),
          ),
      ],
    );
  }
}
