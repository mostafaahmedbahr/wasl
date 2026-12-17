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

  // Overview (docs v1.11).
  String get adminOverviewTitle => isArabic ? 'نظرة عامة' : 'Overview';
  String get adminOverviewSubtitle => isArabic
      ? 'أرقام المنصة كلها لحظة الفتح. اسحب للتحديث.'
      : 'Platform-wide figures as of opening. Pull to refresh.';
  String get adminStatCharities => isArabic ? 'الجمعيات' : 'Charities';
  String get adminStatPeople => isArabic ? 'الحسابات' : 'Accounts';
  String get adminStatCases => isArabic ? 'الحالات' : 'Cases';
  String get adminStatDonations => isArabic ? 'التبرعات' : 'Donations';
  String get adminStatInKind =>
      isArabic ? 'التبرعات العينية' : 'In-kind donations';
  String get adminStatTotal => isArabic ? 'الكل' : 'Total';
  String get adminStatSuspended => isArabic ? 'موقوفة' : 'Suspended';
  String get adminStatDonors => isArabic ? 'متبرعون' : 'Donors';
  String get adminStatStaff => isArabic ? 'موظفو جمعيات' : 'Charity staff';
  String get adminStatCompleted => isArabic ? 'مكتملة' : 'Completed';
  String get adminStatPublished =>
      isArabic ? 'منشورة للمتبرعين' : 'Published to donors';
  String get adminStatConfirmed => isArabic ? 'معتمدة' : 'Confirmed';
  String get adminStatConfirmedAmount =>
      isArabic ? 'مجموع المعتمد' : 'Confirmed total';
  String get adminStatPendingReview =>
      isArabic ? 'قيد المراجعة' : 'Under review';
  String get adminStatRejected => isArabic ? 'مرفوضة' : 'Rejected';
  String get adminStatInKindOpen =>
      isArabic ? 'متاحة للجمعيات' : 'Open to charities';
  String get adminStatInKindReceived => isArabic ? 'تم استلامها' : 'Received';
  String get adminStatReviewTime =>
      isArabic ? 'متوسط وقت اعتماد الإيصال' : 'Average receipt review time';
  String adminStatReviewSample(int count) => isArabic
      ? 'على آخر $count تبرع اتراجع'
      : 'Over the last $count reviewed donations';
  String get adminStatNoReviews =>
      isArabic ? 'لا توجد بيانات بعد' : 'No data yet';
  String get adminStatOpenReports =>
      isArabic ? 'بلاغات مفتوحة' : 'Open reports';
  String get adminStatOpenReportsHint => isArabic
      ? 'اضغط لمراجعة بلاغات المتبرعين'
      : 'Tap to review donor reports';
  String adminDuration(Duration value) {
    if (value.inDays >= 1) {
      final hours = value.inHours % 24;
      return isArabic
          ? '${value.inDays} يوم${hours > 0 ? ' و$hours ساعة' : ''}'
          : '${value.inDays}d${hours > 0 ? ' ${hours}h' : ''}';
    }
    if (value.inHours >= 1) {
      final minutes = value.inMinutes % 60;
      return isArabic
          ? '${value.inHours} ساعة${minutes > 0 ? ' و$minutes دقيقة' : ''}'
          : '${value.inHours}h${minutes > 0 ? ' ${minutes}m' : ''}';
    }
    final minutes = value.inMinutes < 1 ? 1 : value.inMinutes;
    return isArabic ? '$minutes دقيقة' : '${minutes}m';
  }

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
