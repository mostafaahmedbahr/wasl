import 'package:wasl/core/lang/app_strings.dart';

/// Bilingual copy for the more/account tab.
///
/// Kept inside the feature until the project moves to generated ARB files.
extension MoreStringsX on AppStrings {
  String get moreTitle => isArabic ? 'حسابي' : 'My account';
  String get moreSubtitle => isArabic
      ? 'إدارة حسابك وتفضيلاتك.'
      : 'Manage your account and preferences.';

  // Account.
  String get moreAccountSection => isArabic ? 'الحساب' : 'Account';
  String get moreProfileLinkTitle => isArabic ? 'الملف الشخصي' : 'Profile';
  String get moreProfileLinkHint =>
      isArabic ? 'عرض بيانات حسابك' : 'View your account details';

  // Preferences.
  String get morePreferencesSection => isArabic ? 'التفضيلات' : 'Preferences';
  String get moreLanguage => isArabic ? 'اللغة' : 'Language';
  String get moreSwitchLanguage => isArabic ? 'English' : 'العربية';
  String get moreTheme => isArabic ? 'الوضع الداكن' : 'Dark mode';
  String get moreThemeHint => isArabic
      ? 'استخدم ألواناً داكنة مريحة للعين'
      : 'Use a darker palette that is easier on the eyes';

  // About.
  String get moreAboutSection => isArabic ? 'عن التطبيق' : 'About';
  String get moreVersion => isArabic ? 'الإصدار' : 'Version';
  String get moreAboutApp => isArabic ? 'عن وصل' : 'About WASL';
  String get moreAboutHint =>
      isArabic ? 'تعرّف على رسالة وصل' : 'Learn about the WASL mission';
  String get moreAboutBody => isArabic
      ? 'وصل منصة خيرية تربط الجمعيات والمتبرعين حول سجل أسر موثوق، '
            'لتصل المساعدة إلى مستحقيها بشفافية وكرامة.\n\n'
            'معاً... نصل للخير.'
      : 'WASL is a charity platform that connects charities and donors '
            'around one trusted household registry, so help reaches the '
            'people who need it with dignity and transparency.\n\n'
            'Together we reach good.';
  String get morePrivacy => isArabic ? 'الخصوصية والشروط' : 'Privacy & terms';
  String get morePrivacyHint => isArabic
      ? 'كيف نحمي بياناتك وبيانات الأسر'
      : 'How we protect your data and family privacy';
  String get morePrivacyBody => isArabic
      ? 'نحترم خصوصية الأسر وبياناتك. لا نعرض أرقاماً قومية كاملة، '
            'ولا تُشارك بياناتك إلا بالقدر اللازم لتقديم الخدمة.\n\n'
            'باستخدامك وصل فإنك توافق على استخدام بياناتك لتحسين '
            'تجربة التبرع وحماية سجل الأسر.'
      : 'We respect family and personal privacy. Full national IDs are '
            'never displayed, and your data is shared only as far as '
            'needed to provide the service.\n\n'
            'By using WASL you agree to the use of your data to improve '
            'the giving experience and protect the household registry.';

  // Sign out.
  String get moreSignOut => isArabic ? 'تسجيل الخروج' : 'Sign out';
  String get moreSignOutHint => isArabic
      ? 'إنهاء الجلسة على هذا الجهاز.'
      : 'End this session on this device.';
  String get moreSignOutConfirmTitle =>
      isArabic ? 'تسجيل الخروج؟' : 'Sign out?';
  String get moreSignOutConfirmBody => isArabic
      ? 'ستحتاج إلى إدخال بياناتك مرة أخرى للوصول إلى حسابك.'
      : 'You will need to enter your credentials again to access your account.';
  String get moreCancel => isArabic ? 'إلغاء' : 'Cancel';
  String get moreClose => isArabic ? 'إغلاق' : 'Close';
}
