import 'package:wasl/core/widgets/app_error_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Post-auth confirmation panel. Shown inline so signing out returns to the
/// same form without leaving the auth flow.
class AuthSignedInPanel extends StatelessWidget {
  const AuthSignedInPanel({
    required this.user,
    required this.onSignOut,
    this.isSigningOut = false,
    this.errorCode,
    super.key,
  });

  final AppUser user;
  final VoidCallback onSignOut;
  final bool isSigningOut;
  final String? errorCode;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Column(
      children: [
        _SuccessBadge(size: 84.r),
        SizedBox(height: 20.sp),
        Text(
          strings.authSignedInTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplash,
            fontSize: 25.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 6.sp),
        Text(
          strings.authWelcomeName(user.displayName),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.accent,
            fontSize: 15.5.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 20.sp),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
          ),
          child: Column(
            children: [
              _InfoRow(
                label: strings.authSignedInAs,
                value: user.email,
                ltr: true,
              ),
              SizedBox(height: 10.sp),
              _InfoRow(
                label: strings.authAccountType,
                value: user.isStaff
                    ? (user.staffRole?.label(strings.isArabic) ??
                          strings.authCharity)
                    : user.isCharity
                    ? strings.authCharity
                    : strings.authDonor,
              ),
              if (user.governorate != null) ...[
                SizedBox(height: 10.sp),
                _InfoRow(
                  label: strings.authGovernorate,
                  value: RegistrationCatalog.governorateLabel(
                    user.governorate,
                    strings.isArabic,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (user.isCharityPending) ...[
          SizedBox(height: 14.sp),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.hourglass_top_rounded,
                      size: 17.r,
                      color: AppColors.accent,
                    ),
                    SizedBox(width: 7.r),
                    Text(
                      strings.authPendingTitle,
                      style: TextStyle(
                        color: AppColors.onSplash,
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.sp),
                Text(
                  strings.authPendingBody,
                  style: TextStyle(
                    color: AppColors.onSplashMuted.withValues(alpha: 0.82),
                    fontSize: 12.5.sp,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (errorCode != null) ...[
          SizedBox(height: 14.sp),
          AppErrorBanner(message: strings.authError(errorCode)),
        ],
        SizedBox(height: 22.sp),
        OutlinedButton.icon(
          onPressed: isSigningOut ? null : onSignOut,
          style: OutlinedButton.styleFrom(
            minimumSize: Size.fromHeight(52.r),
            foregroundColor: AppColors.onSplash,
            side: BorderSide(color: Colors.white.withValues(alpha: 0.24)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            textStyle: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
          ),
          icon: isSigningOut
              ? SizedBox(
                  width: 16.r,
                  height: 16.r,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.onSplash,
                  ),
                )
              : Icon(Icons.logout_rounded, size: 18.r),
          label: Text(strings.authSignOut),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.ltr = false});

  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 92.r,
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.onSplashMuted.withValues(alpha: 0.72),
              fontSize: 12.sp,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textDirection: ltr ? TextDirection.ltr : null,
            style: TextStyle(
              color: AppColors.onSplash,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _SuccessBadge extends StatelessWidget {
  const _SuccessBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.splashMiddle,
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.65),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.28),
            blurRadius: size * 0.45,
          ),
        ],
      ),
      child: Icon(
        Icons.check_rounded,
        size: size * 0.46,
        color: AppColors.accent,
      ),
    );
  }
}
