import 'package:flutter/material.dart';

class LangState {
  const LangState(this.locale);

  final Locale locale;

  bool get isArabic => locale.languageCode == 'ar';

  TextDirection get direction =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;
}
