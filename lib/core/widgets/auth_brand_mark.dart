import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/wasl_logo.dart';

/// Branded logo disc used above auth titles.
class AuthBrandMark extends StatelessWidget {
  const AuthBrandMark({this.size = 88, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final side = size.r;
    final logoSize = side * 0.72;

    return Container(
      width: side,
      height: side,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF0F2A1C),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.5),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.2),
            blurRadius: 30.r,
          ),
        ],
      ),
      child: Center(
        child: WaslLogo(size: logoSize, radius: logoSize * 0.28),
      ),
    );
  }
}
