import 'package:flutter/material.dart';

import '../theme/wasl_colors.dart';

/// Circular back action tuned for the dark authentication backdrop.
class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () => Navigator.of(context).maybePop(),
      icon: Icon(
        isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
        color: WaslColors.accent,
        size: 21,
      ),
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.07),
        side: BorderSide(color: WaslColors.accent.withValues(alpha: 0.35)),
        shape: const CircleBorder(),
        minimumSize: const Size(44, 44),
      ),
    );
  }
}
