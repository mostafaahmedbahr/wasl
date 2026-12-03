import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/profile/presentation/profile_strings.dart';

/// Branded profile summary shown at the top of the profile screen.
class ProfileHeroCard extends StatelessWidget {
  const ProfileHeroCard({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final pending = user.isCharityPending;
    final displayName = user.displayName.trim();

    return Container(
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.splashMiddle, AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(26.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.26),
            blurRadius: 26.r,
            offset: Offset(0, 12.r),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -58.r,
            right: -34.r,
            child: _Glow(size: 150.r),
          ),
          Positioned(
            bottom: -70.r,
            left: -40.r,
            child: _Glow(size: 120.r),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Avatar(initials: _initials(user.displayName), size: 62.r),
                  SizedBox(width: 14.r),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName.isEmpty
                              ? strings.profileTitle
                              : displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.onSplash,
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 3.r),
                        Text(
                          user.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            color: AppColors.onSplashMuted,
                            fontSize: 12.5.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18.r),
              Wrap(
                spacing: 8.r,
                runSpacing: 8.r,
                children: [
                  _Pill(
                    icon: user.isCharity
                        ? Icons.business_rounded
                        : Icons.volunteer_activism_rounded,
                    label: user.isCharity
                        ? strings.profileCharity
                        : strings.profileDonor,
                  ),
                  _Pill(
                    label: pending
                        ? strings.profileStatusPending
                        : strings.profileStatusActive,
                    dotColor: pending ? AppColors.accent : AppColors.secondary,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return '?';

    final first = String.fromCharCode(parts.first.runes.first);
    if (parts.length == 1) return first;
    return '$first${String.fromCharCode(parts.last.runes.first)}';
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials, required this.size});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.12),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.7),
          width: 1.5,
        ),
      ),
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.accent,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, this.icon, this.dotColor});

  final String label;
  final IconData? icon;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 6.r),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Icon(icon, size: 14.r, color: AppColors.accent)
          else if (dotColor != null)
            Container(
              width: 7.r,
              height: 7.r,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          SizedBox(width: 6.r),
          Text(
            label,
            style: TextStyle(
              color: AppColors.onSplash,
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.05),
      ),
    );
  }
}
