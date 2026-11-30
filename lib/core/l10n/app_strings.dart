import 'package:flutter/material.dart';

/// Minimal bilingual copy for the Phase 1 slice.
/// Full AR/EN localization moves to ARB files in a later slice.
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  bool get isArabic => locale.languageCode == 'ar';

  String get loginTitle => isArabic ? 'تسجيل الدخول' : 'Sign in';
  String get emailLabel => isArabic ? 'البريد الإلكتروني' : 'Email';
  String get passwordLabel => isArabic ? 'كلمة المرور' : 'Password';
  String get loginButton => isArabic ? 'دخول' : 'Sign in';
  String get emailRequired =>
      isArabic ? 'أدخل بريداً إلكترونياً صحيحاً' : 'Enter a valid email';
  String get passwordRequired =>
      isArabic ? 'كلمة المرور مطلوبة' : 'Password is required';
  String get signInFailed =>
      isArabic ? 'تعذّر تسجيل الدخول. حاول مرة أخرى.' : 'Sign in failed. Try again.';

  String get organizationsTitle => isArabic ? 'الجمعيات' : 'Organizations';
  String get staffTitle => isArabic ? 'الفرق' : 'Teams';
  String get auditTitle => isArabic ? 'سجل العمليات' : 'Audit log';
  String get pending => isArabic ? 'بانتظار الاعتماد' : 'Pending approval';
  String get approved => isArabic ? 'معتمدة' : 'Approved';
  String get suspended => isArabic ? 'موقوفة' : 'Suspended';
  String get approve => isArabic ? 'اعتماد' : 'Approve';
  String get approvedMessage =>
      isArabic ? 'تم اعتماد الجمعية وتسجيل العملية.' : 'Organization approved and audited.';
  String get noPermission =>
      isArabic ? 'لا تملك صلاحية هذه العملية.' : 'You do not have permission.';
  String get backendError =>
      isArabic ? 'حدث خطأ في الخدمة. حاول لاحقاً.' : 'Service error. Try again later.';
  String get membershipChanged =>
      isArabic ? 'تم تحديث العضوية وتسجيل العملية.' : 'Membership updated and audited.';
  String get emptyOrganizations =>
      isArabic ? 'لا توجد جمعيات لعرضها.' : 'No organizations yet.';
  String get signOut => isArabic ? 'خروج' : 'Sign out';
  String get demoHint => isArabic
      ? 'وضع العرض: بيانات محلية حتى يتم ربط مشروع Firebase.'
      : 'Demo mode: local data until Firebase is connected.';
}
