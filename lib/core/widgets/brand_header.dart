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
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                WaslColors.secondary.withValues(alpha: 0.30),
                WaslColors.primary.withValues(alpha: 0.08),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: WaslColors.primary.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const WaslLogo(size: 64),
        ),
        const SizedBox(height: 14),
        Text(
          AppConfig.appName,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: WaslColors.primary,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          strings.tagline,
          textAlign: TextAlign.center,
          style: TextStyle(color: WaslColors.muted, fontSize: 14),
        ),
        const SizedBox(height: 12),
        Container(
          width: 42,
          height: 2,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: const LinearGradient(
              colors: [WaslColors.primary, WaslColors.accent],
            ),
          ),
        ),
      ],
    );
  }
}
