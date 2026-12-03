import 'package:flutter/material.dart';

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
    final screen = context.screen;
    final strings = context.strings;
    final pending = user.isCharityPending;
    final displayName = user.displayName.trim();

    return Container(
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.all(screen.scale(20)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.splashMiddle, AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(screen.scale(26)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.26),
            blurRadius: screen.scale(26),
            offset: Offset(0, screen.scale(12)),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -screen.scale(58),
            right: -screen.scale(34),
            child: _Glow(size: screen.scale(150)),
          ),
          Positioned(
            bottom: -screen.scale(70),
            left: -screen.scale(40),
            child: _Glow(size: screen.scale(120)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Avatar(
                    initials: _initials(user.displayName),
                    size: screen.scale(62),
                  ),
                  SizedBox(width: screen.scale(14)),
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
                            fontSize: screen.sp(19),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: screen.scale(3)),
                        Text(
                          user.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            color: AppColors.onSplashMuted,
                            fontSize: screen.sp(12.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: screen.scale(18)),
              Wrap(
                spacing: screen.scale(8),
                runSpacing: screen.scale(8),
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
    final screen = context.screen;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screen.scale(10),
        vertical: screen.scale(6),
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(screen.scale(30)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Icon(icon, size: screen.scale(14), color: AppColors.accent)
          else if (dotColor != null)
            Container(
              width: screen.scale(7),
              height: screen.scale(7),
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          SizedBox(width: screen.scale(6)),
          Text(
            label,
            style: TextStyle(
              color: AppColors.onSplash,
              fontSize: screen.sp(11.5),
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
