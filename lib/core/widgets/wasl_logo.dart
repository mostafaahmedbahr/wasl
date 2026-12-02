import 'package:flutter/material.dart';

import '../config/app_assets.dart';
import '../config/app_config.dart';
import '../theme/app_colors.dart';

/// The official WASL mark, clipped to a soft squircle.
class WaslLogo extends StatelessWidget {
  const WaslLogo({this.size = 64, this.radius, super.key});

  final double size;

  /// Defaults to a proportional squircle radius.
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final corner = radius ?? size * 0.28;

    return Semantics(
      label: AppConfig.appName,
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(corner),
        child: Image.asset(
          AppAssets.logo,
          width: size,
          height: size,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: AppColors.background,
            child: Icon(
              Icons.volunteer_activism_rounded,
              size: size * 0.55,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
