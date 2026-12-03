import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

import '../add_case_strings.dart';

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
    final screen = context.screen;
    final current = file;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: screen.sp(13),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (required)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screen.scale(7),
                  vertical: screen.scale(2),
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(screen.scale(20)),
                ),
                child: Text(
                  context.strings.addCaseRequired,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: screen.sp(9.5),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        if (hint != null) ...[
          SizedBox(height: screen.scale(3)),
          Text(
            hint!,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: screen.sp(11),
            ),
          ),
        ],
        SizedBox(height: screen.scale(8)),
        AspectRatio(
          aspectRatio: aspectRatio,
          child: current == null
              ? _EmptyImageTile(
                  label: label,
                  hint: hint,
                  onTap: onPick,
                )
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
    final screen = context.screen;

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
              SizedBox(height: screen.scale(4)),
              Text(
                field.errorText ?? '',
                style: TextStyle(
                  color: AppColors.error,
                  fontSize: screen.sp(11),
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
    final screen = context.screen;

    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(screen.scale(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(screen.scale(16)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(screen.scale(16)),
            border: Border.all(color: AppColors.border, width: 1.2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: screen.scale(42),
                height: screen.scale(42),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.add_a_photo_outlined,
                  size: screen.scale(20),
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: screen.scale(8)),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: screen.sp(12.5),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: screen.scale(2)),
              Text(
                hint ?? context.strings.addCaseImageHint,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: screen.sp(10.5),
                ),
              ),
            ],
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
    final screen = context.screen;

    return ClipRRect(
      borderRadius: BorderRadius.circular(screen.scale(16)),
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
                color: AppColors.background,
                alignment: Alignment.center,
                child: snapshot.hasError
                    ? Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.muted,
                        size: screen.scale(28),
                      )
                    : SizedBox(
                        width: screen.scale(22),
                        height: screen.scale(22),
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
            top: screen.scale(6),
            right: screen.scale(6),
            child: Material(
              color: AppColors.text.withValues(alpha: 0.55),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: Padding(
                  padding: EdgeInsets.all(screen.scale(5)),
                  child: Icon(
                    Icons.close_rounded,
                    size: screen.scale(16),
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: screen.scale(10),
            right: screen.scale(10),
            bottom: screen.scale(8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: screen.sp(11.5),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onPick,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.symmetric(
                      horizontal: screen.scale(8),
                    ),
                  ),
                  icon: Icon(
                    Icons.sync_rounded,
                    size: screen.scale(14),
                  ),
                  label: Text(
                    context.strings.addCaseChange,
                    style: TextStyle(fontSize: screen.sp(10.5)),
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
