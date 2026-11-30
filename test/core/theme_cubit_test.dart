import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/theme/cubit/theme_cubit.dart';

void main() {
  test('toggles between light and dark', () {
    final cubit = ThemeCubit();
    expect(cubit.state.mode, ThemeMode.system);

    cubit.setMode(ThemeMode.dark);
    expect(cubit.state.isDark, isTrue);

    cubit.toggle();
    expect(cubit.state.mode, ThemeMode.light);
  });
}
