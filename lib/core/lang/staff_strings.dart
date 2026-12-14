import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/lang/app_strings.dart';

/// Bilingual copy for charity staff (docs v1.9).
extension StaffStringsX on AppStrings {
  String get staffTitle => isArabic ? 'الموظفين' : 'Staff';
  String get staffMoreHint => isArabic
      ? 'أضف موظفين وحدد صلاحية كل واحد'
      : 'Add staff and choose what each may do';
  String get staffEmpty => isArabic
      ? 'لم تضف موظفين بعد. كل موظف يدخل بحسابه وصلاحياته.'
      : 'No staff yet. Each member signs in with their own account and role.';
  String get staffAdd => isArabic ? 'إضافة موظف' : 'Add staff member';
  String get staffInactive => isArabic ? 'موقوف' : 'Turned off';
  String get staffChangeRole => isArabic ? 'تغيير الصلاحية' : 'Change role';
  String get staffDeactivate => isArabic ? 'إيقاف الحساب' : 'Turn off';
  String get staffActivate => isArabic ? 'إعادة التفعيل' : 'Turn back on';
  String get staffUpdated => isArabic ? 'تم الحفظ' : 'Saved';
  String staffDeactivateConfirm(String name) => isArabic
      ? 'إيقاف حساب $name؟ لن يستطيع الدخول للجمعية حتى تعيد تفعيله.'
      : 'Turn off $name? They cannot work for the charity until you turn them back on.';
  String get staffConfirm => isArabic ? 'تأكيد' : 'Confirm';
  String get staffCancel => isArabic ? 'إلغاء' : 'Cancel';

  String get staffFormIntro => isArabic
      ? 'هتعمل حساب للموظف بكلمة مرور مؤقتة. أول ما يدخل هيطلب منه يغيرها.'
      : 'You create the account with a temporary password; they must change it on first sign-in.';
  String get staffNameLabel => isArabic ? 'اسم الموظف' : 'Full name';
  String get staffEmailLabel => isArabic ? 'البريد الإلكتروني' : 'Email';
  String get staffPasswordLabel =>
      isArabic ? 'كلمة المرور المؤقتة' : 'Temporary password';
  String get staffRoleLabel => isArabic ? 'الصلاحية' : 'Role';
  String get staffNameInvalid => isArabic
      ? 'اكتب الاسم (من 2 إلى 120 حرف)'
      : 'Enter the name (2 to 120 characters)';
  String get staffCreate => isArabic ? 'إنشاء الحساب' : 'Create account';
  String staffCreated(String email) => isArabic
      ? 'تم إنشاء الحساب. ابعت للموظف البريد $email وكلمة المرور المؤقتة.'
      : 'Account created. Give $email and the temporary password to the staff member.';

  String roleHint(OrgRole role) => switch (role) {
    OrgRole.orgAdmin =>
      isArabic
          ? 'كل الصلاحيات: الموافقة والنشر والموظفين'
          : 'Everything: approval, publishing and staff',
    OrgRole.registrationClerk =>
      isArabic
          ? 'تسجيل الحالات وتعديل بياناتها'
          : 'Registers cases and edits their data',
    OrgRole.socialResearcher =>
      isArabic
          ? 'تسجيل الحالات واستكمال البحث'
          : 'Registers cases and completes research',
    OrgRole.caseReviewer =>
      isArabic
          ? 'مراجعة الحالات: قبول أو رفض أو طلب استكمال'
          : 'Reviews cases: accept, reject or ask for more',
    OrgRole.aidOfficer =>
      isArabic
          ? 'مراجعة التبرعات وتسجيل المساعدات والتسليم'
          : 'Reviews donations, records and delivers aid',
    OrgRole.viewer =>
      isArabic ? 'عرض الحالات والتقارير فقط' : 'Views cases and reports only',
  };

  String get staffSetPasswordTitle =>
      isArabic ? 'اختر كلمة مرور جديدة' : 'Choose a new password';
  String staffSetPasswordIntro(String org) => isArabic
      ? 'دخلت بكلمة مرور مؤقتة من ${org.isEmpty ? 'الجمعية' : org}. اختر كلمة مرور خاصة بك قبل ما تكمل.'
      : 'You signed in with a temporary password from ${org.isEmpty ? 'your charity' : org}. Choose your own before you continue.';
  String get staffNewPassword =>
      isArabic ? 'كلمة المرور الجديدة' : 'New password';
  String get staffConfirmPassword =>
      isArabic ? 'تأكيد كلمة المرور' : 'Confirm password';
  String get staffSavePassword =>
      isArabic ? 'حفظ والمتابعة' : 'Save and continue';
  String get staffSignOut => isArabic ? 'تسجيل الخروج' : 'Sign out';

  String staffError(String? code) => switch (code) {
    'email_in_use' =>
      isArabic
          ? 'البريد ده مستخدم في حساب تاني. لو كنت بدأت تضيف الموظف ده قبل كده، اكتب نفس كلمة المرور المؤقتة.'
          : 'This email belongs to another account. If you started adding this member before, use the same temporary password.',
    'invalid_email' =>
      isArabic ? 'البريد الإلكتروني غير صحيح.' : 'The email is not valid.',
    'weak_password' =>
      isArabic ? 'كلمة المرور ضعيفة.' : 'The password is too weak.',
    'requires_recent_login' =>
      isArabic
          ? 'سجّل الخروج وادخل تاني ثم غيّر كلمة المرور.'
          : 'Sign out, sign in again, then change the password.',
    'permission_denied' =>
      isArabic
          ? 'غير مسموح. إدارة الموظفين للجمعية أو مدير النظام فيها فقط.'
          : 'Not allowed. Only the charity or its organization admin manages staff.',
    'not_signed_in' => isArabic ? 'سجّل الدخول أولاً.' : 'Sign in first.',
    'not_org_member' =>
      isArabic
          ? 'حسابك غير مرتبط بجمعية.'
          : 'Your account is not linked to a charity.',
    'firebase_unavailable' =>
      isArabic
          ? 'الخدمة غير متاحة على هذا الجهاز.'
          : 'The service is not available on this device.',
    'staff_load_failed' =>
      isArabic ? 'تعذّر تحميل الموظفين.' : 'Could not load staff.',
    'password_update_failed' =>
      isArabic
          ? 'تعذّر حفظ كلمة المرور. حاول مجدداً.'
          : 'Could not save the password. Try again.',
    _ =>
      isArabic ? 'حدث خطأ. حاول مجدداً.' : 'Something went wrong. Try again.',
  };
}
