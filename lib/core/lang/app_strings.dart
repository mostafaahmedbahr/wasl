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
  String get refresh => isArabic ? 'تحديث' : 'Refresh';
  String get back => isArabic ? 'رجوع' : 'Back';

  String get onboardingSkip => isArabic ? 'تخطي' : 'Skip';
  String get onboardingNext => isArabic ? 'التالي' : 'Next';
  String get onboardingGetStarted => isArabic ? 'ابدأ الآن' : 'Get started';

  String get onboardingTitle1 =>
      isArabic ? 'منصة واحدة تجمع الخير' : 'One platform for giving';
  String get onboardingBody1 => isArabic
      ? 'وصل تربط الجمعيات والمتبرعين والباحثين الميدانيين حول سجل موحّد للأسر.'
      : 'WASL connects charities, donors and field researchers around one trusted household registry.';

  String get onboardingTitle2 =>
      isArabic ? 'خصوصية تحمي الأسر' : 'Privacy that protects families';
  String get onboardingBody2 => isArabic
      ? 'التطابق يتم ببصمة مشفّرة، ولا يُحفظ الرقم القومي كاملاً في الجهاز أو التطبيق.'
      : 'Matching uses a secure HMAC; full national IDs are never stored on the device or in the app.';

  String get onboardingTitle3 =>
      isArabic ? 'أثر واضح بثقة' : 'Clear impact, trusted';
  String get onboardingBody3 => isArabic
      ? 'تبرعاتك مرتبطة بإيصالات، ولا تتحرك العدّادات إلا بعد تأكيد الجمعية.'
      : 'Donations are receipt-based, and counters move only after the charity confirms.';

  String get onboardingDoneTitle =>
      isArabic ? 'أهلاً بك في وصل' : 'Welcome to WASL';
  String get onboardingDoneBody => tagline;
  String get onboardingReplay => isArabic ? 'إعادة العرض' : 'Replay intro';
}
