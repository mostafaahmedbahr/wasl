import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/features/abuse_reports/data/models/abuse_report.dart';

/// Bilingual copy for abuse reports (docs v1.11): the donor's report sheet
/// and the app admin's reports screen.
extension AbuseReportsStringsX on AppStrings {
  // Donor.
  String get reportOpenButton =>
      isArabic ? 'إبلاغ عن مشكلة' : 'Report a problem';
  String get reportSheetTitle =>
      isArabic ? 'إبلاغ إدارة وصل' : 'Report to WASL';
  String get reportSheetBody => isArabic
      ? 'بلاغك بيوصل لإدارة التطبيق بس، والجمعية مش هتعرف مين بلّغ.'
      : 'Only the app admins see your report; the charity will not know who sent it.';
  String get reportAbout => isArabic ? 'البلاغ عن' : 'Report about';
  String get reportReason => isArabic ? 'السبب' : 'Reason';
  String get reportDetails => isArabic ? 'التفاصيل' : 'Details';
  String reportDetailsHint(bool required) => required
      ? (isArabic
            ? 'اكتب اللي حصل (١٠ حروف على الأقل)'
            : 'Describe what happened (at least 10 characters)')
      : (isArabic ? 'تفاصيل إضافية (اختياري)' : 'More details (optional)');
  String get reportSend => isArabic ? 'إرسال البلاغ' : 'Send report';
  String get reportSent => isArabic
      ? 'وصل بلاغك وهيتراجع من إدارة وصل.'
      : 'Report received. WASL admins will review it.';
  String reportAlreadySent(AbuseReportStatus status) => status.isOpen
      ? (isArabic
            ? 'أنت بلّغت عن ده قبل كده، والبلاغ قيد المراجعة.'
            : 'You already reported this; it is under review.')
      : (isArabic
            ? 'أنت بلّغت عن ده قبل كده، والإدارة راجعت البلاغ.'
            : 'You already reported this, and the admins reviewed it.');

  String reportTargetLabel(AbuseReportTarget target) => switch (target) {
    AbuseReportTarget.publicCase => isArabic ? 'الحالة' : 'The case',
    AbuseReportTarget.charity => isArabic ? 'الجمعية' : 'The charity',
  };

  String reportReasonLabel(AbuseReportReason reason) => switch (reason) {
    AbuseReportReason.fraud =>
      isArabic ? 'احتيال أو جمع فلوس مشبوه' : 'Fraud or suspicious fundraising',
    AbuseReportReason.fakeCase =>
      isArabic ? 'حالة مش حقيقية أو بيانات غلط' : 'Fake case or false details',
    AbuseReportReason.duplicate => isArabic ? 'حالة مكررة' : 'Duplicate case',
    AbuseReportReason.inappropriate =>
      isArabic ? 'محتوى غير لائق' : 'Inappropriate content',
    AbuseReportReason.other => isArabic ? 'سبب آخر' : 'Something else',
  };

  // Admin.
  String get reportsAdminTitle => isArabic ? 'البلاغات' : 'Reports';
  String get reportsAdminSubtitle => isArabic
      ? 'بلاغات المتبرعين عن الحالات والجمعيات.'
      : 'Donor reports about cases and charities.';
  String get reportsAdminMoreHint => isArabic
      ? 'راجع بلاغات المتبرعين وخد قرار'
      : 'Review donor reports and decide';
  String get reportsEmpty =>
      isArabic ? 'لا توجد بلاغات في هذا القسم.' : 'No reports in this section.';
  String reportStatusLabel(AbuseReportStatus status) => switch (status) {
    AbuseReportStatus.open => isArabic ? 'مفتوحة' : 'Open',
    AbuseReportStatus.resolved => isArabic ? 'تمت المعالجة' : 'Resolved',
    AbuseReportStatus.dismissed => isArabic ? 'مرفوضة' : 'Dismissed',
  };
  String reportBy(String name) => isArabic ? 'من: $name' : 'From: $name';
  String reportCharity(String name) =>
      isArabic ? 'الجمعية: $name' : 'Charity: $name';
  String reportCase(String title) =>
      isArabic ? 'الحالة: $title' : 'Case: $title';
  String reportDecisionNote(String note) =>
      isArabic ? 'ملاحظة القرار: $note' : 'Decision note: $note';
  String get reportOpenCase => isArabic ? 'فتح الحالة' : 'Open case';
  String get reportSuspendCharity =>
      isArabic ? 'إيقاف الجمعية' : 'Suspend charity';
  String get reportResolve => isArabic ? 'تمت المعالجة' : 'Resolved';
  String get reportDismiss => isArabic ? 'رفض البلاغ' : 'Dismiss';
  String reportDecisionTitle(AbuseReportStatus decision) =>
      decision == AbuseReportStatus.resolved
      ? (isArabic ? 'قفل البلاغ: تمت المعالجة' : 'Close as resolved')
      : (isArabic ? 'رفض البلاغ' : 'Dismiss the report');
  String get reportDecisionBody => isArabic
      ? 'اكتب ملاحظة بالقرار، هتتحفظ مع البلاغ.'
      : 'Write a note about the decision; it is saved with the report.';
  String get reportDecisionHint => isArabic ? 'الملاحظة' : 'Note';
  String reportNoteLength(int min, int max) => isArabic
      ? 'الملاحظة من $min إلى $max حرف.'
      : 'The note must be $min–$max characters.';
  String reportSuspendBody(String name) => isArabic
      ? 'هيتوقف حساب «$name» وكل موظفيها فوراً، وحالاتها مش هتقبل تبرعات. تقدر تعيد تفعيلها من «المستخدمون».'
      : '“$name” and all its staff are stopped at once. You can reactivate it from Users.';
  String reportResolvedToast(String title) =>
      isArabic ? 'اتقفل البلاغ عن «$title»' : 'Report on “$title” resolved';
  String reportDismissedToast(String title) =>
      isArabic ? 'اترفض البلاغ عن «$title»' : 'Report on “$title” dismissed';

  String reportError(String? code) => switch (code) {
    'already_reported' =>
      isArabic ? 'أنت بلّغت عن ده قبل كده.' : 'You already reported this.',
    'already_decided' =>
      isArabic
          ? 'البلاغ ده اتاخد فيه قرار بالفعل.'
          : 'This report was already decided.',
    'case_not_found' =>
      isArabic ? 'الحالة دي مش موجودة.' : 'This case does not exist.',
    'invalid_details' =>
      isArabic
          ? 'التفاصيل لازم تكون من ${AbuseReport.otherDetailsMin} إلى ${AbuseReport.detailsMax} حرف مع «سبب آخر»، وبحد أقصى ${AbuseReport.detailsMax}.'
          : 'Details must be ${AbuseReport.otherDetailsMin}–${AbuseReport.detailsMax} characters with “Something else”, and at most ${AbuseReport.detailsMax}.',
    'invalid_note' => reportNoteLength(
      AbuseReport.noteMin,
      AbuseReport.noteMax,
    ),
    'permission_denied' =>
      isArabic
          ? 'لا تملك صلاحية لهذا الإجراء.'
          : 'You do not have permission for this.',
    'not_signed_in' => isArabic ? 'سجّل الدخول من جديد.' : 'Sign in again.',
    'firebase_unavailable' =>
      isArabic
          ? 'الخدمة غير متاحة على هذا الجهاز.'
          : 'The service is not available on this device.',
    'report_send_failed' =>
      isArabic
          ? 'تعذّر إرسال البلاغ. حاول مرة أخرى.'
          : 'Could not send the report. Try again.',
    'report_decide_failed' =>
      isArabic
          ? 'تعذّر حفظ القرار. حاول مرة أخرى.'
          : 'Could not save the decision. Try again.',
    _ =>
      isArabic
          ? 'تعذّر تحميل البلاغات. تأكد من الاتصال وحاول مجدداً.'
          : 'Could not load the reports. Check the connection and try again.',
  };
}
