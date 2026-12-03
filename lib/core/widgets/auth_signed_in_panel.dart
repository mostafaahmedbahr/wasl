import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_error_banner.dart';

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
    final screen = context.screen;
    final strings = context.strings;

    return Column(
      children: [
        _SuccessBadge(size: screen.scale(84)),
        SizedBox(height: screen.sp(20)),
        Text(
          strings.authSignedInTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplash,
            fontSize: screen.sp(25),
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: screen.sp(6)),
        Text(
          strings.authWelcomeName(user.displayName),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.accent,
            fontSize: screen.sp(15.5),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: screen.sp(20)),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(screen.scale(16)),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(screen.scale(20)),
            border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
          ),
          child: Column(
            children: [
              _InfoRow(
                label: strings.authSignedInAs,
                value: user.email,
                ltr: true,
              ),
              SizedBox(height: screen.sp(10)),
              _InfoRow(
                label: strings.authAccountType,
                value: user.isCharity ? strings.authCharity : strings.authDonor,
              ),
              if (user.governorate != null) ...[
                SizedBox(height: screen.sp(10)),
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
          SizedBox(height: screen.sp(14)),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(screen.scale(14)),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(screen.scale(16)),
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
                      size: screen.scale(17),
                      color: AppColors.accent,
                    ),
                    SizedBox(width: screen.scale(7)),
                    Text(
                      strings.authPendingTitle,
                      style: TextStyle(
                        color: AppColors.onSplash,
                        fontSize: screen.sp(13.5),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screen.sp(6)),
                Text(
                  strings.authPendingBody,
                  style: TextStyle(
                    color: AppColors.onSplashMuted.withValues(alpha: 0.82),
                    fontSize: screen.sp(12.5),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (errorCode != null) ...[
          SizedBox(height: screen.sp(14)),
          AuthErrorBanner(message: strings.authError(errorCode)),
        ],
        SizedBox(height: screen.sp(22)),
        OutlinedButton.icon(
          onPressed: isSigningOut ? null : onSignOut,
          style: OutlinedButton.styleFrom(
            minimumSize: Size.fromHeight(screen.scale(52)),
            foregroundColor: AppColors.onSplash,
            side: BorderSide(color: Colors.white.withValues(alpha: 0.24)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(screen.scale(16)),
            ),
            textStyle: TextStyle(
              fontSize: screen.sp(14),
              fontWeight: FontWeight.w600,
            ),
          ),
          icon: isSigningOut
              ? SizedBox(
                  width: screen.scale(16),
                  height: screen.scale(16),
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.onSplash,
                  ),
                )
              : Icon(Icons.logout_rounded, size: screen.scale(18)),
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
    final screen = context.screen;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: screen.scale(92),
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.onSplashMuted.withValues(alpha: 0.72),
              fontSize: screen.sp(12),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textDirection: ltr ? TextDirection.ltr : null,
            style: TextStyle(
              color: AppColors.onSplash,
              fontSize: screen.sp(13),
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
