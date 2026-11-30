import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/lang/cubit/lang_cubit.dart';

void main() {
  test('starts Arabic RTL and toggles to English LTR', () {
    final cubit = LangCubit();
    expect(cubit.state.isArabic, isTrue);
    expect(cubit.state.direction.toString(), 'TextDirection.rtl');

    cubit.toggle();
    expect(cubit.state.locale.languageCode, 'en');
    expect(cubit.state.direction.toString(), 'TextDirection.ltr');

    cubit.setLocale(const Locale('ar'));
    expect(cubit.state.isArabic, isTrue);
  });
}
