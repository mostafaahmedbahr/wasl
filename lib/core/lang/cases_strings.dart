import 'package:wasl/core/lang/app_strings.dart';

/// Bilingual copy for a charity's cases list and the case details screen.
///
/// Field labels shared with the add-case form (name, phone, counts...) come
/// from `add_case_strings.dart` so both screens use the same words.
extension CasesStringsX on AppStrings {
  // List.
  String get casesTitle => isArabic ? 'حالات الجمعية' : 'Our cases';
  String casesSubtitle(int count) => isArabic
      ? (count == 0
            ? 'لا توجد حالات مسجلة بعد'
            : 'عدد الحالات المحمّلة: $count')
      : (count == 0 ? 'No cases registered yet' : '$count cases loaded');
  String get casesSearchHint => isArabic
      ? 'ابحث بالاسم أو الكود أو آخر 4 أرقام أو التليفون'
      : 'Search by name, code, last 4 ID digits or phone';
  String get casesAll => isArabic ? 'الكل' : 'All';
  String get casesEmpty => isArabic
      ? 'لا توجد حالات بعد. أضف أول حالة من تبويب «إضافة».'
      : 'No cases yet. Add the first one from the “Add” tab.';
  String get casesNoResults =>
      isArabic ? 'لا توجد حالات مطابقة' : 'No matching cases';
  String casesFamilySize(int size) => isArabic
      ? (size == 1 ? 'فرد واحد' : 'أسرة من $size أفراد')
      : (size == 1 ? '1 person' : 'Family of $size');
  String get casesStatTotal => isArabic ? 'الإجمالي' : 'Total';
  String get casesStatWaiting => isArabic ? 'في الانتظار' : 'Waiting';
  String get casesStatAccepted => isArabic ? 'مقبولة' : 'Accepted';
  String get casesStatUrgent => isArabic ? 'احتياج عاجل' : 'Urgent';
  String casesUrgentNeeds(int count) => isArabic
      ? (count == 1 ? 'احتياج عاجل' : '$count احتياجات عاجلة')
      : (count == 1 ? '1 urgent need' : '$count urgent needs');
  String get casesDonorTitle => isArabic ? 'الحالات' : 'Cases';
  String get casesDonorSoon => isArabic
      ? 'قريباً: تصفّح الحالات المنشورة من الجمعيات والتبرع لها.'
      : 'Soon: browse the cases charities publish and donate to them.';

  // Details.
  String get caseDetailsTitle => isArabic ? 'تفاصيل الحالة' : 'Case details';
  String get caseDetailsPreviousAid =>
      isArabic ? 'المساعدات السابقة' : 'Previous aid';
  String get caseDetailsHistory => isArabic ? 'سجل الحالة' : 'Status history';
  String get caseDetailsAddedBy => isArabic ? 'أضافها' : 'Added by';
  String get caseDetailsBalance =>
      isArabic ? 'الفرق الشهري' : 'Monthly balance';
  String get caseDetailsCallPhone => isArabic ? 'اتصال' : 'Call';
  String get caseDetailsCallFailed => isArabic
      ? 'تعذّر فتح الاتصال على هذا الجهاز.'
      : 'Could not open the dialer on this device.';
  String get caseDetailsCallHead =>
      isArabic ? 'اتصال برب الأسرة' : 'Call the head of household';
  String get caseDetailsCodeCopied =>
      isArabic ? 'تم نسخ كود الحالة' : 'Case code copied';
  String get caseDetailsFamilyMembers => isArabic ? 'أفراد' : 'Members';
  String get caseDetailsFinance => isArabic ? 'الوضع المالي' : 'Finances';
  String get caseDetailsCreated =>
      isArabic ? 'تم تسجيل الحالة' : 'Case registered';
  String get caseDetailsNeedsShort => isArabic ? 'احتياجات' : 'Needs';
  String get caseDetailsIncomeShort => isArabic ? 'الدخل' : 'Income';
  String get caseDetailsExpensesShort => isArabic ? 'المصروفات' : 'Expenses';
  String get caseDetailsCopyPhone => isArabic ? 'نسخ الرقم' : 'Copy number';
  String get caseDetailsPhoneCopied =>
      isArabic ? 'تم نسخ الرقم' : 'Number copied';
  String get caseDetailsImageFailed =>
      isArabic ? 'تعذّر تحميل الصورة' : 'Could not load the image';
  String caseDetailsYears(int age) => isArabic ? '$age سنة' : '$age yrs';
  String caseDetailsStatusChange(String from, String to) =>
      from.isEmpty ? to : '$from ← $to';

  String casesError(String? code) => switch (code) {
    'permission_denied' =>
      isArabic
          ? 'لا تملك صلاحية عرض هذه الحالات. الحالة تظهر للجمعية صاحبتها ولمدير التطبيق فقط.'
          : 'You may not view these cases. A case is visible only to its charity and the app admin.',
    'case_not_found' =>
      isArabic ? 'الحالة غير موجودة أو تم حذفها.' : 'This case does not exist.',
    'not_org_member' =>
      isArabic
          ? 'حسابك غير مرتبط بجمعية، لذلك لا توجد حالات لعرضها.'
          : 'Your account is not linked to a charity, so there are no cases to show.',
    'account_suspended' =>
      isArabic
          ? 'تم إيقاف هذا الحساب من إدارة التطبيق.'
          : 'The app admin suspended this account.',
    'charity_rejected' =>
      isArabic
          ? 'تم رفض الجمعية من إدارة التطبيق، لذلك لا يمكنها عرض حالات.'
          : 'The app admin rejected this charity, so it cannot view cases.',
    'charity_inactive' =>
      isArabic
          ? 'الجمعية غير مفعّلة (isActive = false).'
          : 'This charity is not active (isActive = false).',
    'not_signed_in' => isArabic ? 'سجّل الدخول أولاً.' : 'Sign in first.',
    'firebase_unavailable' =>
      isArabic
          ? 'الخدمة غير متاحة على هذا الجهاز.'
          : 'The service is not available on this device.',
    _ =>
      isArabic
          ? 'تعذّر تحميل الحالات. تأكد من الاتصال وحاول مجدداً.'
          : 'Could not load the cases. Check the connection and try again.',
  };
}
