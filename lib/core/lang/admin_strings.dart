import 'package:wasl/core/lang/app_strings.dart';

/// Bilingual copy for the app-admin screens (charities, all cases, users).
extension AdminStringsX on AppStrings {
  // Shared.
  String get adminRefresh => isArabic ? 'تحديث' : 'Refresh';
  String get adminRetry => isArabic ? 'إعادة المحاولة' : 'Retry';
  String get adminCancel => isArabic ? 'إلغاء' : 'Cancel';
  String get adminSearchHint =>
      isArabic ? 'ابحث بالاسم أو البريد' : 'Search by name or email';
  String get adminNoResults =>
      isArabic ? 'لا توجد نتائج مطابقة' : 'No matching results';

  // Charities.
  String get adminCharitiesTitle => isArabic ? 'الجمعيات' : 'Charities';
  String get adminCharitiesSubtitle => isArabic
      ? 'راجع الجمعيات المسجلة واعتمدها أو ارفضها.'
      : 'Review registered charities and approve or reject them.';
  String get adminCharityPending => isArabic ? 'قيد المراجعة' : 'Pending';
  String get adminCharityApproved => isArabic ? 'معتمدة' : 'Approved';
  String get adminCharityRejected => isArabic ? 'مرفوضة' : 'Rejected';
  String get adminApprove => isArabic ? 'اعتماد' : 'Approve';
  String get adminReject => isArabic ? 'رفض' : 'Reject';
  String get adminRejectConfirmTitle =>
      isArabic ? 'رفض الجمعية؟' : 'Reject this charity?';
  String adminRejectConfirmBody(String name) => isArabic
      ? 'لن تتمكن «$name» من إضافة حالات بعد الرفض. يمكنك اعتمادها لاحقاً.'
      : '“$name” will not be able to add cases. You can approve it later.';
  String get adminNoCharities => isArabic
      ? 'لا توجد جمعيات في هذا القسم.'
      : 'No charities in this section.';
  String adminCharityApprovedToast(String name) =>
      isArabic ? 'تم اعتماد «$name»' : '“$name” approved';
  String adminCharityRejectedToast(String name) =>
      isArabic ? 'تم رفض «$name»' : '“$name” rejected';

  // Cases.
  String get adminCasesTitle => isArabic ? 'كل الحالات' : 'All cases';
  String get adminCasesSubtitle => isArabic
      ? 'أحدث الحالات المسجلة من جميع الجمعيات.'
      : 'The latest cases registered by every charity.';
  String get adminCasesSearchHint => isArabic
      ? 'ابحث بالكود أو الاسم أو الجمعية'
      : 'Search code, name or charity';
  String get adminNoCases =>
      isArabic ? 'لم تُسجَّل حالات بعد.' : 'No cases have been registered yet.';
  String get adminUnknownCharity =>
      isArabic ? 'جمعية غير معروفة' : 'Unknown charity';

  // Users.
  String get adminUsersTitle => isArabic ? 'المستخدمون' : 'Users';
  String get adminUsersSubtitle => isArabic
      ? 'كل حسابات التطبيق، مع إيقاف الحساب أو إعادة تفعيله.'
      : 'Every account, with suspend and reactivate.';
  String get adminFilterAll => isArabic ? 'الكل' : 'All';
  String get adminFilterDonors => isArabic ? 'متبرعون' : 'Donors';
  String get adminFilterCharities => isArabic ? 'جمعيات' : 'Charities';
  String get adminFilterSuspended => isArabic ? 'موقوفون' : 'Suspended';
  String get adminTypeDonor => isArabic ? 'متبرع' : 'Donor';
  String get adminTypeCharity => isArabic ? 'جمعية' : 'Charity';
  String get adminTypeStaff => isArabic ? 'موظف جمعية' : 'Charity staff';
  String get adminTypeAdmin => isArabic ? 'مدير التطبيق' : 'App admin';
  String get adminStatusActive => isArabic ? 'نشط' : 'Active';
  String get adminStatusSuspended => isArabic ? 'موقوف' : 'Suspended';
  String get adminSuspend => isArabic ? 'إيقاف' : 'Suspend';
  String get adminReactivate => isArabic ? 'إعادة تفعيل' : 'Reactivate';
  String get adminYou => isArabic ? 'أنت' : 'You';
  String get adminSuspendConfirmTitle =>
      isArabic ? 'إيقاف الحساب؟' : 'Suspend this account?';
  String adminSuspendConfirmBody(String name) => isArabic
      ? 'لن يتمكن «$name» من تسجيل الدخول حتى تعيد تفعيله.'
      : '“$name” will not be able to sign in until reactivated.';
  String get adminNoUsers => isArabic
      ? 'لا توجد حسابات في هذا القسم.'
      : 'No accounts in this section.';
  String adminUserSuspendedToast(String name) =>
      isArabic ? 'تم إيقاف «$name»' : '“$name” suspended';
  String adminUserReactivatedToast(String name) =>
      isArabic ? 'تمت إعادة تفعيل «$name»' : '“$name” reactivated';

  String adminError(String? code) => switch (code) {
    'permission_denied' =>
      isArabic
          ? 'لا تملك صلاحية مدير التطبيق لهذا الإجراء.'
          : 'You do not have app-admin permission for this.',
    'admin_update_failed' =>
      isArabic
          ? 'تعذّر حفظ التغيير. حاول مرة أخرى.'
          : 'Could not save the change. Try again.',
    'firebase_unavailable' =>
      isArabic
          ? 'الخدمة غير متاحة على هذا الجهاز.'
          : 'The service is not available on this device.',
    _ =>
      isArabic
          ? 'تعذّر تحميل البيانات. تأكد من الاتصال وحاول مجدداً.'
          : 'Could not load the data. Check the connection and try again.',
  };
}
