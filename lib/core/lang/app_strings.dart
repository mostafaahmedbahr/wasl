import 'package:flutter/material.dart';

/// Minimal bilingual copy for the core shell.
/// Feature copy moves to ARB files with each feature slice.
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  bool get isArabic => locale.languageCode == 'ar';

  String get appName => isArabic ? 'وصل' : 'WASL';
  String get tagline => isArabic ? 'معاً... نصل للخير' : 'Together we reach good';
  String get coreReady =>
      isArabic ? 'الأساس جاهز' : 'Foundation ready';
  String get coreHint => isArabic
      ? 'تم تهيئة التطبيق واللغة والثيم. الميزات تُضاف تدريجياً.'
      : 'App, language and theme are configured. Features are added slice by slice.';
  String get switchLanguage =>
      isArabic ? 'English' : 'العربية';
  String get switchTheme =>
      isArabic ? 'تغيير المظهر' : 'Toggle theme';
  String get firebaseReady =>
      isArabic ? 'Firebase جاهز' : 'Firebase ready';
}
