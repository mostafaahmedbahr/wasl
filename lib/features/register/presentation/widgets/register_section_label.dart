import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Gold-accented section divider inside the sign-up form.
class RegisterSectionLabel extends StatelessWidget {
  const RegisterSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return Padding(
      padding: EdgeInsets.only(top: screen.sp(18), bottom: screen.sp(10)),
      child: Row(
        children: [
          Container(
            width: screen.scale(3),
            height: screen.scale(14),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(screen.scale(2)),
            ),
          ),
          SizedBox(width: screen.scale(8)),
          Text(
            text,
            style: TextStyle(
              color: AppColors.onSplash,
              fontSize: screen.sp(13.5),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
