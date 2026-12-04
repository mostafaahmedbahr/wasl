import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/more_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Who is signed in: logo or initials, name, email and status, with an
/// "edit charity details" shortcut for charities.
class MoreIdentityCard extends StatelessWidget {
  const MoreIdentityCard({required this.user, this.onEdit, super.key});

  final AppUser user;

  /// Charities only.
  final VoidCallback? onEdit;

  String get _name {
    final org = user.organizationNameAr?.trim() ?? '';
    if (user.isCharity && org.isNotEmpty) return org;
    return user.displayName.trim();
  }

  (String, Color)? _status(AppStrings strings) {
    if (user.isCharity) {
      return switch (user.organizationStatus) {
        'approved' => (strings.moreStatusApproved, AppColors.secondary),
        'rejected' => (strings.moreStatusRejected, AppColors.onSplashError),
        _ => (strings.moreStatusPending, AppColors.accent),
      };
    }
    if (user.isDonor) return (strings.moreDonorBadge, AppColors.secondary);
    if (user.isAppAdmin) return (strings.moreAdminBadge, AppColors.accent);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final status = _status(strings);

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.splashMiddle, AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(26.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.24),
            blurRadius: 24.r,
            offset: Offset(0, 10.r),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _Avatar(name: _name, logoUrl: user.organizationLogoUrl),
              SizedBox(width: 14.r),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _name.isEmpty ? user.email : _name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.onSplash,
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 3.r),
                    Text(
                      user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        color: AppColors.onSplashMuted,
                        fontSize: 12.sp,
                      ),
                    ),
                    if (status != null) ...[
                      SizedBox(height: 8.r),
                      _StatusPill(label: status.$1, dot: status.$2),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (onEdit != null) ...[
            SizedBox(height: 14.r),
            OutlinedButton.icon(
              onPressed: onEdit,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.onSplash,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                minimumSize: Size.fromHeight(44.r),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              icon: Icon(Icons.edit_outlined, size: 18.r),
              label: Text(strings.moreEditCharity),
            ),
          ],
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, this.logoUrl});

  final String name;
  final String? logoUrl;

  String get _initials {
    final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p.characters.first).join();
  }

  @override
  Widget build(BuildContext context) {
    final initials = Center(
      child: Text(
        _initials,
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 20.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    return Container(
      width: 64.r,
      height: 64.r,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.onSplash,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
      ),
      child: logoUrl == null
          ? initials
          : Image.network(
              logoUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => initials,
            ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.dot});

  final String label;
  final Color dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 4.r),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7.r,
            height: 7.r,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          SizedBox(width: 6.r),
          Text(
            label,
            style: TextStyle(
              color: AppColors.onSplash,
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
