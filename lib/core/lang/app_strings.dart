import 'package:flutter/material.dart';

/// Bilingual copy for the core shell and login feature.
/// Feature copy moves to ARB files as each feature grows.
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  bool get isArabic => locale.languageCode == 'ar';

  String get appName => isArabic ? 'وصل' : 'WASL';
  String get tagline => isArabic ? 'معاً... نصل للخير' : 'Together we reach good';
  String get coreReady => isArabic ? 'الأساس جاهز' : 'Foundation ready';
  String get coreHint => isArabic
      ? 'تم تهيئة التطبيق واللغة والثيم. الميزات تُضاف تدريجياً.'
      : 'App, language and theme are configured. Features are added slice by slice.';
  String get switchLanguage => isArabic ? 'English' : 'العربية';
  String get switchTheme => isArabic ? 'تغيير المظهر' : 'Toggle theme';
  String get firebaseReady => isArabic ? 'Firebase جاهز' : 'Firebase ready';

  String get demoReady => isArabic ? 'وضع العرض جاهز' : 'Demo mode ready';
  String get loginTitle => isArabic ? 'تسجيل الدخول' : 'Sign in';
  String get loginHint => isArabic
      ? 'أدخل بيانات حسابك للمتابعة إلى منصة وصل.'
      : 'Enter your account details to continue to WASL.';
  String get email => isArabic ? 'البريد الإلكتروني' : 'Email';
  String get password => isArabic ? 'كلمة المرور' : 'Password';
  String get signIn => isArabic ? 'دخول' : 'Sign in';
  String get signOut => isArabic ? 'خروج' : 'Sign out';
  String get showPassword => isArabic ? 'إظهار كلمة المرور' : 'Show password';
  String get hidePassword => isArabic ? 'إخفاء كلمة المرور' : 'Hide password';
  String get welcome => isArabic ? 'مرحباً' : 'Welcome';
  String get signedInAs => isArabic ? 'مسجّل الدخول كـ' : 'Signed in as';

  String get invalidEmail => isArabic
      ? 'أدخل بريداً إلكترونياً صحيحاً'
      : 'Enter a valid email address';
  String get requiredPassword =>
      isArabic ? 'كلمة المرور مطلوبة' : 'Password is required';
  String get emptyFields => isArabic
      ? 'أكمل البريد الإلكتروني وكلمة المرور'
      : 'Complete email and password';

  String loginError(String code) => switch (code) {
        'invalid_credentials' =>
          isArabic ? 'بيانات الدخول غير صحيحة' : 'Invalid email or password',
        'empty_fields' => emptyFields,
        _ => isArabic ? 'تعذّر تسجيل الدخول' : 'Unable to sign in',
      };

  String get organizationsTitle => isArabic ? 'الجمعيات' : 'Organizations';
  String get staffTitle => isArabic ? 'الفريق' : 'Team';
  String get approve => isArabic ? 'اعتماد' : 'Approve';
  String get suspend => isArabic ? 'تعليق' : 'Suspend';
  String get assign => isArabic ? 'تعيين' : 'Assign';
  String get uidLabel => isArabic ? 'معرف المستخدم' : 'User UID';
  String get approved => isArabic ? 'معتمدة' : 'Approved';
  String get pending => isArabic ? 'قيد الاعتماد' : 'Pending';
  String get suspended => isArabic ? 'معلّقة' : 'Suspended';
  String get emptyOrganizations =>
      isArabic ? 'لا توجد جمعيات لعرضها' : 'No organizations to show';
  String get emptyTeam => isArabic ? 'لا يوجد أعضاء في الفريق' : 'No team members';
  String get orgApproved => isArabic ? 'تم اعتماد الجمعية' : 'Organization approved';
  String get orgSuspended => isArabic ? 'تم تعليق الجمعية' : 'Organization suspended';
  String get membershipChanged =>
      isArabic ? 'تم تحديث العضوية' : 'Membership updated';
  String get noPermission => isArabic ? 'لا توجد صلاحية' : 'No permission';
  String get backendError => isArabic ? 'تعذّر إكمال العملية' : 'Operation failed';
  String get openOrganizations =>
      isArabic ? 'إدارة الجمعيات والفريق' : 'Organizations and team';

  String roleLabel(String backendValue) => switch (backendValue) {
        'SUPER_ADMIN' => isArabic ? 'مدير المنصة' : 'Platform admin',
        'ORG_ADMIN' => isArabic ? 'مدير جمعية' : 'Organization admin',
        'ORG_STAFF' => isArabic ? 'موظف جمعية' : 'Organization staff',
        'FIELD_RESEARCHER' => isArabic ? 'باحث ميداني' : 'Field researcher',
        'DONOR' => isArabic ? 'متبرع' : 'Donor',
        _ => isArabic ? 'بدون دور' : 'No role',
      };
}
