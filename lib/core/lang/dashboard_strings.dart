import 'package:wasl/core/lang/app_strings.dart';

/// Bilingual copy for the charity dashboard screen.
extension DashboardStringsX on AppStrings {
  String get dashboardTitle => isArabic ? 'لوحة التحكم' : 'Dashboard';
  String get dashboardFallbackCharity =>
      isArabic ? 'جمعية خيرية' : 'Charity organization';
  String dashboardGreeting(String charityName) =>
      isArabic ? 'مرحباً، $charityName' : 'Welcome, $charityName';
  String get dashboardSubtitle => isArabic
      ? 'متابعة الحالات والاحتياجات العاجلة يومياً'
      : 'Daily overview of cases and urgent needs';

  String get dashboardStatusPending =>
      isArabic ? 'قيد المراجعة' : 'Pending review';
  String get dashboardStatusApproved => isArabic ? 'معتمدة' : 'Approved';
  String get dashboardStatusRejected => isArabic ? 'مرفوضة' : 'Rejected';

  String dashboardPendingDonations(int count) => isArabic
      ? (count == 1
            ? 'تبرع واحد بانتظار مراجعتك'
            : '$count تبرعات بانتظار مراجعتك')
      : (count == 1
            ? '1 donation waiting for your review'
            : '$count donations waiting for your review');
  String get dashboardPendingDonationsHint => isArabic
      ? 'راجع الإيصالات واعتمدها عشان شريط التمويل يتحرك.'
      : 'Review the receipts so the funding bar moves.';
  String get dashboardReviewNow => isArabic ? 'راجع الآن' : 'Review now';

  String get dashboardPendingNoticeTitle =>
      isArabic ? 'الجمعية قيد الاعتماد' : 'Charity pending approval';
  String get dashboardPendingNoticeBody => isArabic
      ? 'يمكنك تجهيز الحالات وإدارتها داخلياً، وسيتم تفعيل النشر والتبرعات فور اعتماد الإدارة.'
      : 'You can register and manage cases internally; publishing and donations unlock after admin approval.';
  String get dashboardRejectedNoticeTitle =>
      isArabic ? 'تم رفض طلب الاعتماد' : 'Approval rejected';
  String get dashboardRejectedNoticeBody => isArabic
      ? 'يرجى التواصل مع إدارة التطبيق لمراجعة بيانات الجمعية.'
      : 'Please contact the app administration to review your charity details.';

  String get dashboardKpiTotal => isArabic ? 'إجمالي الحالات' : 'Total cases';
  String get dashboardKpiWaiting =>
      isArabic ? 'قيد الانتظار' : 'Waiting review';
  String get dashboardKpiApproved => isArabic ? 'حالات معتمدة' : 'Approved';
  String get dashboardKpiUrgent => isArabic ? 'احتياج عاجل' : 'Urgent needs';

  String get dashboardBeneficiariesLabel =>
      isArabic ? 'إجمالي المستفيدين' : 'People covered';
  String get dashboardThisMonthLabel =>
      isArabic ? 'حالات هذا الشهر' : 'Added this month';
  String get dashboardEstimatedNeedsLabel =>
      isArabic ? 'تكلفة الاحتياجات' : 'Estimated needs';

  String get dashboardActionAddCase => isArabic ? 'إضافة حالة' : 'Add case';

  String get dashboardPipelineTitle =>
      isArabic ? 'حالة سير الملفات' : 'Case pipeline';
  String get dashboardAttentionTitle =>
      isArabic ? 'تحتاج متابعة عاجلة' : 'Needs attention';
  String get dashboardAttentionEmpty => isArabic
      ? 'لا توجد حالات عاجلة أو معلّقة حالياً.'
      : 'No urgent or pending cases right now.';

  String get dashboardTopNeedsTitle =>
      isArabic ? 'أبرز الاحتياجات المطلوبة' : 'Top requested needs';
  String dashboardNeedSummary(int count, int urgentCount) {
    if (isArabic) {
      return urgentCount > 0
          ? '$count احتياج ($urgentCount عاجل)'
          : '$count احتياج';
    }
    return urgentCount > 0
        ? '$count needs ($urgentCount urgent)'
        : '$count needs';
  }

  String dashboardReadyTitle(int count) =>
      isArabic ? 'جاهزة للتسليم ($count)' : 'Ready to deliver ($count)';
  String get dashboardReadyHint => isArabic
      ? 'المبلغ اكتمل لهذه الحالات. سلّم المساعدة للأسرة ثم اضغط «تم توصيل المساعدة» من صفحة الحالة.'
      : 'These cases are fully funded. Deliver the aid, then tap "Aid delivered" on the case page.';
  String dashboardReadyCollected(String collected, String required) =>
      isArabic
      ? 'اتجمع $collected من $required جنيه'
      : '$collected of $required EGP collected';
  String dashboardReadyMore(int count) =>
      isArabic ? '+ $count حالات أخرى' : '+ $count more';

  String get dashboardRecentCasesTitle =>
      isArabic ? 'أحدث الحالات المسجلة' : 'Recent cases';
  String get dashboardViewAll => isArabic ? 'عرض الكل' : 'View all';

  String get dashboardEmptyTitle =>
      isArabic ? 'ابدأ بتسجيل أول حالة' : 'Start by adding your first case';
  String get dashboardEmptyBody => isArabic
      ? 'ستظهر هنا مؤشرات الجمعية والحالات العاجلة وأحدث الملفات بمجرد إضافة أول حالة.'
      : 'Organization metrics, urgent cases and recent files will appear here once you add your first case.';

  String dashboardTruncated(int count) => isArabic
      ? 'تعرض اللوحة ملخص أحدث $count حالة.'
      : 'Dashboard metrics are computed from the newest $count cases.';
}
