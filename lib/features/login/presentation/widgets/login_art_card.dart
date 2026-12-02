import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';

/// Ambient imagery panel with the giving icon and privacy note.
class LoginArtCard extends StatelessWidget {
  const LoginArtCard({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return AspectRatio(
      aspectRatio: 1.35,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/onboarding_giving.png',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const ColoredBox(color: Color(0xFF0B2519)),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x0005100B), Color(0xCC05100B)],
                ),
              ),
            ),
            Positioned.directional(
              textDirection: Directionality.of(context),
              bottom: 18,
              start: 20,
              child: Row(
                children: [
                  const Icon(
                    Icons.volunteer_activism_outlined,
                    size: 18,
                    color: WaslColors.accent,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    strings.authPrivacyNote,
                    style: const TextStyle(
                      color: Color(0xE6FFF7E4),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
