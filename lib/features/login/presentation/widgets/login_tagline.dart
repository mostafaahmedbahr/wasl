import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';

/// Gold divider and tagline rendered under the auth panel.
class LoginTagline extends StatelessWidget {
  const LoginTagline({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 22, height: 1, color: WaslColors.accent),
        const SizedBox(width: 10),
        Text(
          strings.tagline,
          style: TextStyle(
            color: WaslColors.accent.withValues(alpha: 0.8),
            fontSize: 11,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}
