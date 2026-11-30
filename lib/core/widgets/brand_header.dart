import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../lang/app_strings.dart';
import '../theme/wasl_colors.dart';
import 'wasl_logo.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({required this.strings, super.key});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const WaslLogo(size: 72),
        const SizedBox(height: 12),
        Text(
          AppConfig.appName,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: WaslColors.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          strings.tagline,
          textAlign: TextAlign.center,
          style: TextStyle(color: WaslColors.muted),
        ),
      ],
    );
  }
}
