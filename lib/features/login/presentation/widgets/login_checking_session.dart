import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Placeholder shown while an existing Firebase session is restored.
class LoginCheckingSession extends StatelessWidget {
  const LoginCheckingSession({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280.r,
      child: Center(
        child: CircularProgressIndicator(
          color: AppColors.accent,
          strokeWidth: 2.4,
          constraints: BoxConstraints(minWidth: 24.r, minHeight: 24.r),
        ),
      ),
    );
  }
}
