import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

import 'package:wasl/core/lang/add_case_strings.dart';

/// Image picker tile with a local preview before upload.
class CaseImageField extends StatelessWidget {
  const CaseImageField({
    required this.label,
    required this.file,
    required this.onPick,
    required this.onRemove,
    this.hint,
    this.required = false,
    this.aspectRatio = 1.55,
    super.key,
  });

  final String label;
  final String? hint;
  final XFile? file;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final bool required;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final current = file;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(width: 6.r),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 7.r, vertical: 2.r),
              decoration: BoxDecoration(
                color: required
                    ? AppColors.accent.withValues(alpha: 0.16)
                    : AppColors.muted.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                required
                    ? context.strings.addCaseRequired
                    : context.strings.addCaseOptional,
                style: TextStyle(
                  color: required ? AppColors.text : AppColors.muted,
                  fontSize: 9.5.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        if (hint != null) ...[
          SizedBox(height: 3.r),
          Text(
            hint!,
            style: TextStyle(color: AppColors.muted, fontSize: 11.sp),
          ),
        ],
        SizedBox(height: 8.r),
        AspectRatio(
          aspectRatio: aspectRatio,
          child: current == null
              ? _EmptyImageTile(label: label, hint: hint, onTap: onPick)
              : _FilledImageTile(
                  file: current,
                  label: label,
                  onPick: onPick,
                  onRemove: onRemove,
                ),
        ),
      ],
    );
  }
}

/// [FormField] wrapper so required images participate in step validation.
class CaseImageFormField extends StatelessWidget {
  const CaseImageFormField({
    required this.label,
    required this.file,
    required this.onPick,
    required this.onRemove,
    this.hint,
    this.required = false,
    this.validator,
    this.aspectRatio = 1.55,
    super.key,
  });

  final String label;
  final String? hint;
  final XFile? file;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final bool required;
  final FormFieldValidator<XFile>? validator;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return FormField<XFile>(
      key: ValueKey('$label-${file?.path}'),
      initialValue: file,
      validator: validator,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CaseImageField(
              label: label,
              hint: hint,
              file: file,
              required: required,
              aspectRatio: aspectRatio,
              onPick: onPick,
              onRemove: onRemove,
            ),
            if (field.hasError) ...[
              SizedBox(height: 4.r),
              Text(
                field.errorText ?? '',
                style: TextStyle(
                  color: AppColors.error,
                  fontSize: 11.sp,
                  height: 1.35,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _EmptyImageTile extends StatelessWidget {
  const _EmptyImageTile({
    required this.label,
    required this.hint,
    required this.onTap,
  });

  final String label;
  final String? hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // The visible text is a generic call to action, so name the slot.
    return Semantics(
      label: label,
      button: true,
      child: Material(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.r),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.border, width: 1.2),
            ),
            padding: EdgeInsets.symmetric(horizontal: 8.r),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 42.r,
                  height: 42.r,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.add_a_photo_outlined,
                    size: 20.r,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: 8.r),
                Text(
                  context.strings.addCaseTapToAttach,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.r),
                Text(
                  hint ?? context.strings.addCaseImageHint,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.muted, fontSize: 10.5.sp),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilledImageTile extends StatelessWidget {
  const _FilledImageTile({
    required this.file,
    required this.label,
    required this.onPick,
    required this.onRemove,
  });

  final XFile file;
  final String label;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Stack(
        fit: StackFit.expand,
        children: [
          FutureBuilder<Uint8List>(
            future: file.readAsBytes(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return Image.memory(snapshot.data!, fit: BoxFit.cover);
              }
              return Container(
                color: AppColors.surfaceMuted,
                alignment: Alignment.center,
                child: snapshot.hasError
                    ? Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.muted,
                        size: 28.r,
                      )
                    : SizedBox(
                        width: 22.r,
                        height: 22.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
              );
            },
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.text.withValues(alpha: 0.65),
                  ],
                  stops: const [0.55, 1],
                ),
              ),
            ),
          ),
          Positioned(
            top: 6.r,
            right: 6.r,
            child: Material(
              color: AppColors.text.withValues(alpha: 0.55),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: Padding(
                  padding: EdgeInsets.all(5.r),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16.r,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 10.r,
            right: 10.r,
            bottom: 8.r,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onPick,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.symmetric(horizontal: 8.r),
                  ),
                  icon: Icon(Icons.sync_rounded, size: 14.r),
                  label: Text(
                    context.strings.addCaseChange,
                    style: TextStyle(fontSize: 10.5.sp),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
