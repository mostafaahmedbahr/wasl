import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/org_profile_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Logo preview with change/remove actions.
class OrgProfileLogoCard extends StatelessWidget {
  const OrgProfileLogoCard({
    required this.url,
    required this.isUploading,
    required this.onPick,
    required this.onRemove,
    super.key,
  });

  final String? url;
  final bool isUploading;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final hasLogo = url != null && url!.isNotEmpty;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 72.r,
            height: 72.r,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: AppColors.border),
            ),
            child: isUploading
                ? const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: AppColors.primary,
                    ),
                  )
                : hasLogo
                ? Image.network(
                    url!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const _Placeholder(),
                  )
                : const _Placeholder(),
          ),
          SizedBox(width: 14.r),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.orgProfileLogoSection,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6.r),
                Wrap(
                  spacing: 6.r,
                  children: [
                    OutlinedButton.icon(
                      onPressed: isUploading ? null : onPick,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        minimumSize: Size(0, 36.r),
                      ),
                      icon: Icon(Icons.photo_camera_outlined, size: 16.r),
                      label: Text(
                        hasLogo
                            ? strings.orgProfileChangeLogo
                            : strings.orgProfileAddLogo,
                      ),
                    ),
                    if (hasLogo)
                      TextButton(
                        onPressed: isUploading ? null : onRemove,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.error,
                          minimumSize: Size(0, 36.r),
                        ),
                        child: Text(strings.orgProfileRemoveLogo),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.apartment_rounded, size: 32.r, color: AppColors.muted);
  }
}
