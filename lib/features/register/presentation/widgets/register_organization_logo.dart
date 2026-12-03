import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/config/app_config.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Charity logo picker with upload state and required-on-production validation.
class RegisterOrganizationLogo extends StatelessWidget {
  const RegisterOrganizationLogo({
    required this.url,
    required this.isUploading,
    required this.onPick,
    super.key,
  });

  final String? url;
  final bool isUploading;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final hasLogo = url != null && url!.isNotEmpty;

    return FormField<bool>(
      validator: (_) {
        if (AppConfig.cloudinaryConfigured && !hasLogo) {
          return strings.authLogoRequired;
        }
        return null;
      },
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: isUploading ? null : onPick,
              borderRadius: BorderRadius.circular(18.r),
              child: Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: SizedBox(
                        width: 58.r,
                        height: 58.r,
                        child: _LogoPreview(url: url),
                      ),
                    ),
                    SizedBox(width: 12.r),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.authOrgLogo,
                            style: TextStyle(
                              color: AppColors.onSplash,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 3.r),
                          Text(
                            strings.authOrgLogoHint,
                            style: TextStyle(
                              color: AppColors.onSplashMuted.withValues(
                                alpha: 0.7,
                              ),
                              fontSize: 11.sp,
                            ),
                          ),
                          SizedBox(height: 6.r),
                          Text(
                            hasLogo
                                ? strings.authChangeLogo
                                : strings.authAddLogo,
                            style: TextStyle(
                              color: AppColors.accent,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isUploading)
                      SizedBox(
                        width: 18.r,
                        height: 18.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.accent,
                        ),
                      )
                    else
                      Icon(
                        Icons.upload_rounded,
                        size: 20.r,
                        color: AppColors.accent,
                      ),
                  ],
                ),
              ),
            ),
            if (field.hasError && !hasLogo) ...[
              SizedBox(height: 6.r),
              Text(
                field.errorText!,
                style: TextStyle(
                  color: AppColors.onSplashError,
                  fontSize: 11.5.sp,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _LogoPreview extends StatelessWidget {
  const _LogoPreview({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return Container(
        color: Colors.white.withValues(alpha: 0.06),
        child: Icon(
          Icons.add_photo_alternate_outlined,
          color: AppColors.accent,
          size: 26.r,
        ),
      );
    }

    return Image.network(
      url!,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Icon(
        Icons.broken_image_outlined,
        color: AppColors.accent,
        size: 24.r,
      ),
    );
  }
}
