import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Rounded illustration card with a gradient fade and a floating icon badge.
class OnboardingImageCard extends StatelessWidget {
  const OnboardingImageCard({
    required this.imagePath,
    required this.icon,
    super.key,
  });

  final String imagePath;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final radius = BorderRadius.circular(screen.scale(30));

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: screen.scale(380)),
        child: AspectRatio(
          aspectRatio: 1.18,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.45),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.16),
                  blurRadius: screen.scale(36),
                  offset: Offset(0, screen.scale(14)),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => ColoredBox(
                      color: AppColors.splashMiddle,
                      child: Icon(
                        icon,
                        size: screen.scale(64),
                        color: AppColors.accent.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x00000000),
                          Color(0x00000000),
                          Color(0x99050D08),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.bottomStart,
                    child: Padding(
                      padding: EdgeInsets.all(screen.scale(16)),
                      child: _IconBadge(icon: icon),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final size = screen.scale(52);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xCC0B2418),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.75)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.3),
            blurRadius: screen.scale(18),
          ),
        ],
      ),
      child: Icon(icon, size: screen.scale(25), color: AppColors.accent),
    );
  }
}
