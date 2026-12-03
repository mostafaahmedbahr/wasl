import 'package:flutter/material.dart';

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
    final screen = context.screen;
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
              borderRadius: BorderRadius.circular(screen.scale(18)),
              child: Container(
                padding: EdgeInsets.all(screen.scale(12)),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(screen.scale(18)),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(screen.scale(12)),
                      child: SizedBox(
                        width: screen.scale(58),
                        height: screen.scale(58),
                        child: _LogoPreview(url: url),
                      ),
                    ),
                    SizedBox(width: screen.scale(12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.authOrgLogo,
                            style: TextStyle(
                              color: AppColors.onSplash,
                              fontSize: screen.sp(14),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: screen.scale(3)),
                          Text(
                            strings.authOrgLogoHint,
                            style: TextStyle(
                              color: AppColors.onSplashMuted.withValues(
                                alpha: 0.7,
                              ),
                              fontSize: screen.sp(11),
                            ),
                          ),
                          SizedBox(height: screen.scale(6)),
                          Text(
                            hasLogo
                                ? strings.authChangeLogo
                                : strings.authAddLogo,
                            style: TextStyle(
                              color: AppColors.accent,
                              fontSize: screen.sp(12),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isUploading)
                      SizedBox(
                        width: screen.scale(18),
                        height: screen.scale(18),
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.accent,
                        ),
                      )
                    else
                      Icon(
                        Icons.upload_rounded,
                        size: screen.scale(20),
                        color: AppColors.accent,
                      ),
                  ],
                ),
              ),
            ),
            if (field.hasError && !hasLogo) ...[
              SizedBox(height: screen.scale(6)),
              Text(
                field.errorText!,
                style: TextStyle(
                  color: AppColors.onSplashError,
                  fontSize: screen.sp(11.5),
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
    final screen = context.screen;

    if (url == null || url!.isEmpty) {
      return Container(
        color: Colors.white.withValues(alpha: 0.06),
        child: Icon(
          Icons.add_photo_alternate_outlined,
          color: AppColors.accent,
          size: screen.scale(26),
        ),
      );
    }

    return Image.network(
      url!,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Icon(
        Icons.broken_image_outlined,
        color: AppColors.accent,
        size: screen.scale(24),
      ),
    );
  }
}
