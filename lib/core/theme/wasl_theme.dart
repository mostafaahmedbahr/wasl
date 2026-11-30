import 'package:flutter/material.dart';

import 'wasl_colors.dart';

ThemeData buildWaslTheme({Brightness brightness = Brightness.light}) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: WaslColors.primary,
    secondary: WaslColors.secondary,
    error: WaslColors.error,
    brightness: brightness,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor:
        isDark ? scheme.surface : WaslColors.background,
    fontFamily: 'IBM Plex Sans Arabic',
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? scheme.surface : WaslColors.primary,
      foregroundColor: isDark ? scheme.onSurface : Colors.white,
      centerTitle: true,
      elevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? scheme.surfaceContainerHighest : WaslColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: WaslColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: WaslColors.border),
      ),
    ),
    cardTheme: CardThemeData(
      color: isDark ? scheme.surfaceContainerHighest : WaslColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: WaslColors.border),
      ),
    ),
  );
}
