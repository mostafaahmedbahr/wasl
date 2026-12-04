import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// What the user picked in [showAppImageSourceSheet].
enum AppImageSourceChoice {
  camera,
  gallery,
  remove;

  /// The picker source for [camera] / [gallery]; `null` for [remove].
  ImageSource? get source => switch (this) {
    AppImageSourceChoice.camera => ImageSource.camera,
    AppImageSourceChoice.gallery => ImageSource.gallery,
    AppImageSourceChoice.remove => null,
  };
}

/// Bottom sheet asking where an image should come from: two large camera /
/// gallery cards, plus a remove action when [canRemove] is true.
///
/// Returns `null` when the sheet is dismissed.
Future<AppImageSourceChoice?> showAppImageSourceSheet(
  BuildContext context, {
  String? title,
  bool canRemove = false,
}) {
  return showModalBottomSheet<AppImageSourceChoice>(
    context: context,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
    ),
    builder: (_) => _AppImageSourceSheet(title: title, canRemove: canRemove),
  );
}

class _AppImageSourceSheet extends StatelessWidget {
  const _AppImageSourceSheet({required this.title, required this.canRemove});

  final String? title;
  final bool canRemove;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.strings.isArabic;
    void pick(AppImageSourceChoice choice) => Navigator.of(context).pop(choice);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(18.r, 0, 18.r, 14.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title ?? (isArabic ? 'إضافة صورة' : 'Add a photo'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 4.r),
            Text(
              isArabic
                  ? 'اختر مصدر الصورة، ويفضّل أن تكون واضحة وبإضاءة جيدة.'
                  : 'Choose a source; a clear, well-lit photo works best.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
            ),
            SizedBox(height: 18.r),
            Row(
              children: [
                Expanded(
                  child: _SourceCard(
                    icon: Icons.photo_camera_rounded,
                    label: isArabic ? 'الكاميرا' : 'Camera',
                    hint: isArabic ? 'التقط صورة الآن' : 'Take a photo now',
                    onTap: () => pick(AppImageSourceChoice.camera),
                  ),
                ),
                SizedBox(width: 12.r),
                Expanded(
                  child: _SourceCard(
                    icon: Icons.photo_library_rounded,
                    label: isArabic ? 'المعرض' : 'Gallery',
                    hint: isArabic ? 'اختر صورة محفوظة' : 'Pick a saved photo',
                    onTap: () => pick(AppImageSourceChoice.gallery),
                  ),
                ),
              ],
            ),
            if (canRemove) ...[
              SizedBox(height: 10.r),
              TextButton.icon(
                onPressed: () => pick(AppImageSourceChoice.remove),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.error,
                  minimumSize: Size.fromHeight(46.r),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
                icon: Icon(Icons.delete_outline_rounded, size: 20.r),
                label: Text(
                  isArabic ? 'إزالة الصورة' : 'Remove photo',
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 18.r, horizontal: 10.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.18),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 54.r,
                height: 54.r,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 26.r),
              ),
              SizedBox(height: 10.r),
              Text(
                label,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 2.r),
              Text(
                hint,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(color: AppColors.muted, fontSize: 11.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
