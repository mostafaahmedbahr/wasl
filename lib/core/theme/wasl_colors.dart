import 'package:flutter/material.dart';

/// Brand tokens from the WASL visual identity.
abstract final class WaslColors {
  static const Color primary = Color(0xFF2E7D32);
  static const Color secondary = Color(0xFFA5C66B);
  static const Color accent = Color(0xFFD4AF37);
  static const Color background = Color(0xFFF8F7F1);
  static const Color text = Color(0xFF252D2A);
  static const Color surface = Colors.white;
  static const Color error = Color(0xFFB3261E);
  static const Color muted = Color(0xFF6B756F);
  static const Color border = Color(0xFFE2E6DF);

  /// Deep emerald canvas shared by the authentication surfaces.
  static const Color authBackground = Color(0xFF04100B);

  /// Frosted panel color used by auth cards and feedback surfaces.
  static const Color authSurface = Color(0xF20B1D15);

  /// Primary text color on the dark auth canvas.
  static const Color authText = Color(0xFFFFF7E4);

  /// Muted helper text on the dark auth canvas.
  static const Color authTextMuted = Color(0xB3D7E3D6);

  /// Validation/feedback error color tuned for the dark auth canvas.
  static const Color authError = Color(0xFFFFB4AB);
}
