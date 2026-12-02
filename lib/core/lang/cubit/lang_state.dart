import 'package:flutter/material.dart';

import '../app_strings.dart';

/// Active locale and everything derived from it.
@immutable
class LangState {
  const LangState({this.locale = const Locale('ar')});

  final Locale locale;

  AppStrings get strings => AppStrings(locale);

  bool get isArabic => locale.languageCode == 'ar';

  TextDirection get direction => strings.direction;
}
