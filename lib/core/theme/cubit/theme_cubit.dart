import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'theme_state.dart';

/// Shared theme mode cubit. Persistence is added with the settings feature.
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(const ThemeState(ThemeMode.system));

  void setMode(ThemeMode mode) => emit(ThemeState(mode));

  void toggle() => emit(ThemeState(state.isDark ? ThemeMode.light : ThemeMode.dark));
}
