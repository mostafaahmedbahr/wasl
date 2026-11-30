import 'package:flutter/material.dart';

import 'wasl_colors.dart';

ThemeData buildWaslTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: WaslColors.primary,
    secondary: WaslColors.secondary,
    error: WaslColors.error,
    surface: WaslColors.surface,
    onSurface: WaslColors.text,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: WaslColors.background,
    fontFamily: 'IBM Plex Sans Arabic',
    appBarTheme: const AppBarTheme(
      backgroundColor: WaslColors.primary,
      foregroundColor: Colors.white,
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
      fillColor: WaslColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: WaslColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: WaslColors.border),
      ),
    ),
    cardTheme: CardThemeData(
      color: WaslColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: WaslColors.border),
      ),
    ),
  );
}
