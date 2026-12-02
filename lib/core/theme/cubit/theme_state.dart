import 'package:flutter/material.dart';

/// Active theme mode. Kept separate from [ThemeData] so cubits stay light.
@immutable
class ThemeState {
  const ThemeState({this.mode = ThemeMode.system});

  final ThemeMode mode;

  bool get isDark => mode == ThemeMode.dark;
}
