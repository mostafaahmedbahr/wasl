import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'theme_state.dart';

/// Owns the active theme mode. Persist the choice here when settings land.
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(const ThemeState());

  void setMode(ThemeMode mode) {
    if (mode == state.mode) return;
    emit(ThemeState(mode: mode));
  }

  void toggle() {
    setMode(state.isDark ? ThemeMode.light : ThemeMode.dark);
  }
}
