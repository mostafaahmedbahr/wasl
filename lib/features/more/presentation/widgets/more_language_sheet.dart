import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/more_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Bottom sheet for picking the app language.
///
/// Returns the chosen locale, or `null` when dismissed or the current
/// language was picked again. The caller applies it after the sheet has
/// closed, because changing the language restarts the whole app tree.
Future<Locale?> showMoreLanguageSheet(
  BuildContext context, {
  required Locale current,
}) {
  return showModalBottomSheet<Locale>(
    context: context,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
    ),
    builder: (_) => _MoreLanguageSheet(current: current),
  );
}

class _MoreLanguageSheet extends StatelessWidget {
  const _MoreLanguageSheet({required this.current});

  final Locale current;

  static const _options = [
    (locale: Locale('ar'), badge: 'ع', name: 'العربية', hint: 'Arabic'),
    (locale: Locale('en'), badge: 'En', name: 'English', hint: 'الإنجليزية'),
  ];

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(18.r, 0, 18.r, 14.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.moreLanguageSheetTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 4.r),
            Text(
              strings.moreLanguageSheetHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12.sp,
                height: 1.45,
              ),
            ),
            SizedBox(height: 18.r),
            for (final option in _options) ...[
              _LanguageOption(
                badge: option.badge,
                name: option.name,
                hint: option.hint,
                selected:
                    option.locale.languageCode == current.languageCode,
                onTap: () => Navigator.of(context).pop(
                  option.locale.languageCode == current.languageCode
                      ? null
                      : option.locale,
                ),
              ),
              SizedBox(height: 10.r),
            ],
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.badge,
    required this.name,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final String badge;
  final String name;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18.r);

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? AppColors.primary.withValues(alpha: 0.07)
            : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected
                ? AppColors.primary
                : AppColors.muted.withValues(alpha: 0.25),
            width: selected ? 1.6 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.r, vertical: 13.r),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 42.r,
                  height: 42.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary
                        : AppColors.primary.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(13.r),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: selected ? Colors.white : AppColors.primary,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SizedBox(width: 12.r),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 14.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2.r),
                      Text(
                        hint,
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    key: ValueKey(selected),
                    size: 22.r,
                    color: selected
                        ? AppColors.primary
                        : AppColors.muted.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
