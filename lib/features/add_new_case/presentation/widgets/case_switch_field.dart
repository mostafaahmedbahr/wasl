import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Bordered switch row used for yes/no case questions.
class CaseSwitchField extends StatelessWidget {
  const CaseSwitchField({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    // Wrap SwitchListTile in Material to fix ink splash visibility
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(screen.scale(14)),
          border: Border.all(color: AppColors.border),
        ),
        child: SwitchListTile.adaptive(
          value: value,
          onChanged: onChanged,
          contentPadding: EdgeInsets.symmetric(
            horizontal: screen.scale(14),
            vertical: screen.scale(2),
          ),
          title: Text(
            title,
            style: TextStyle(
              color: AppColors.text,
              fontSize: screen.sp(13.5),
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          subtitle: subtitle == null
              ? null
              : Padding(
                  padding: EdgeInsets.only(top: screen.scale(2)),
                  child: Text(
                    subtitle!,
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: screen.sp(11.5),
                      height: 1.4,
                    ),
                  ),
                ),
          activeThumbColor: AppColors.primary,
        ),
      ),
    );
  }
}
