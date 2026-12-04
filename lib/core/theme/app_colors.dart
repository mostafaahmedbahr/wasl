import 'package:flutter/material.dart';

/// WASL brand tokens and the dark canvas used by the splash screen.
abstract final class AppColors {
  // Brand palette.
  static const Color primary = Color(0xFF2E7D32);
  static const Color secondary = Color(0xFFA5C66B);
  static const Color accent = Color(0xFFD4AF37);

  /// Page canvas behind cards: a soft green-grey that is easy on the eyes.
  static const Color background = Color(0xFFEAF0EC);
  static const Color surface = Colors.white;

  /// Inset areas inside a white card (switch rows, image tiles, sub-cards).
  static const Color surfaceMuted = Color(0xFFF4F8F5);
  static const Color text = Color(0xFF252D2A);
  static const Color muted = Color(0xFF6B756F);
  static const Color border = Color(0xFFDCE4DF);
  static const Color error = Color(0xFFB3261E);
  static const Color warning = Color(0xFFB7791F);

  // Deep emerald canvas reserved for launch and authentication surfaces.
  static const Color splashTop = Color(0xFF06110C);
  static const Color splashMiddle = Color(0xFF0C2A1D);
  static const Color splashBottom = Color(0xFF05100B);
  static const Color onSplash = Color(0xFFFFF7E4);
  static const Color onSplashMuted = Color(0xB3D7E3D6);
  static const Color onSplashError = Color(0xFFFFB4AB);
  static const Color onAccent = Color(0xFF0A1C12);
}
