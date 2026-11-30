import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../theme/wasl_colors.dart';

/// Reusable WASL mark sourced from `assets/images/w3.jpeg`.
class WaslLogo extends StatelessWidget {
  const WaslLogo({this.size = 64, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppConfig.appName,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.28),
        child: Image.asset(
          'assets/images/w3.jpeg',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Icon(
            Icons.handshake_outlined,
            size: size,
            color: WaslColors.primary,
          ),
        ),
      ),
    );
  }
}
