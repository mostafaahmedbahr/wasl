import 'package:flutter/material.dart';

import '../config/app_config.dart';

/// Bilingual copy for the core shell.
///
/// Feature-specific strings live inside their feature until the project
/// switches to generated ARB localizations.
@immutable
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = [Locale('ar'), Locale('en')];

  bool get isArabic => locale.languageCode == 'ar';

  TextDirection get direction =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  String get appName => isArabic ? AppConfig.appNameAr : AppConfig.appNameEn;
  String get tagline => isArabic ? AppConfig.taglineAr : AppConfig.taglineEn;

  String get splashLoading => isArabic ? 'جارٍ تجهيز وصل' : 'Preparing WASL';
  String get splashError =>
      isArabic ? 'تعذّر تجهيز التطبيق' : 'Could not prepare the app';
  String get retry => isArabic ? 'إعادة المحاولة' : 'Try again';
  String get versionLabel => 'v${AppConfig.version}';
  String get back => isArabic ? 'رجوع' : 'Back';
}
