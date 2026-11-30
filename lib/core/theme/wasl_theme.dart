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

  final surface = isDark ? scheme.surfaceContainerHighest : WaslColors.surface;
  final border = isDark ? scheme.outlineVariant : WaslColors.border;

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: isDark ? scheme.surface : WaslColors.background,
    fontFamily: 'IBM Plex Sans Arabic',
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? scheme.surface : WaslColors.primary,
      foregroundColor: isDark ? scheme.onSurface : Colors.white,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
      iconTheme: IconThemeData(color: isDark ? scheme.onSurface : Colors.white),
      shape: Border(
        bottom: BorderSide(
          color: isDark ? scheme.outlineVariant : const Color(0x22FFFFFF),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
        shadowColor: const Color(0x332E7D32),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? scheme.surfaceContainerHighest : surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: _border(border),
      enabledBorder: _border(border),
      focusedBorder: _border(WaslColors.primary, width: 1.6),
      hintStyle: TextStyle(
        color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 8),
      surfaceTintColor: Colors.transparent,
      shadowColor: const Color(0x1A1F2B24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: border),
      ),
    ),
  );
}

OutlineInputBorder _border(Color color, {double width = 1}) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
