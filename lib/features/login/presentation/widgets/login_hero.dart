import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';

/// Welcome headline and supporting copy for the auth surface.
class LoginHero extends StatelessWidget {
  const LoginHero({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.authWelcome,
          style: const TextStyle(
            color: WaslColors.authText,
            fontSize: 30,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          strings.authSubtitle,
          style: const TextStyle(
            color: Color(0xB8D7E3D6),
            fontSize: 14,
            height: 1.65,
          ),
        ),
      ],
    );
  }
}
