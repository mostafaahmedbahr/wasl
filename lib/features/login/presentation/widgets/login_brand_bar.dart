import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/wasl_logo.dart';

/// Top bar with the WASL mark, tagline and trust badge on the auth surface.
class LoginBrandBar extends StatelessWidget {
  const LoginBrandBar({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: WaslColors.accent.withValues(alpha: 0.7)),
          ),
          child: const ClipOval(child: WaslLogo(size: 38)),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'W A S L',
              style: TextStyle(
                color: WaslColors.accent.withValues(alpha: 0.9),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.8,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              strings.tagline,
              style: TextStyle(color: WaslColors.authTextMuted, fontSize: 11),
            ),
          ],
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.verified_user_outlined,
                size: 15,
                color: WaslColors.secondary,
              ),
              const SizedBox(width: 7),
              Text(
                strings.authTrusted,
                style: const TextStyle(
                  color: Color(0xD9D7E3D6),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
