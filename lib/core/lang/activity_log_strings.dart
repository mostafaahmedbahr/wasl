import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/utils/money_format.dart';
import 'package:wasl/features/activity_log/data/models/activity_entry.dart';
import 'package:wasl/core/edit_requests/data/models/edit_request.dart';

/// Bilingual copy for the charity's activity log (docs v1.9).
extension ActivityLogStringsX on AppStrings {
  String get activityTitle => isArabic ? 'سجل النشاط' : 'Activity log';
  String get activitySubtitle => isArabic
      ? 'مين عمل إيه في الحالات والتبرعات والموظفين'
      : 'Who did what on cases, donations and staff';
  String get activityEmpty =>
      isArabic ? 'لا يوجد نشاط بعد.' : 'No activity yet.';
  String get activityUnknownActor => isArabic ? 'عضو سابق' : 'A former member';
  String get activityEditsNote => isArabic
      ? 'تعديل بيانات الحالة نفسها لا يُسجَّل هنا؛ تظهر الحالة والتبرعات والمساعدات والموظفين.'
      : 'Edits to a case’s data are not listed; status, donations, aid and staff are.';

  String activityGroup(ActivityGroup group) => switch (group) {
    ActivityGroup.all => isArabic ? 'الكل' : 'All',
    ActivityGroup.cases => isArabic ? 'الحالات' : 'Cases',
    ActivityGroup.donations => isArabic ? 'التبرعات' : 'Donations',
    ActivityGroup.aid => isArabic ? 'المساعدات' : 'Aid',
    ActivityGroup.staff => isArabic ? 'الموظفين' : 'Staff',
  };

  String _amount(num? amount) => isArabic
      ? '${formatMoney(amount ?? 0)} ج.م'
      : 'EGP ${formatMoney(amount ?? 0)}';

  String _decision(EditRequestStatus? status) => switch (status) {
    EditRequestStatus.approved => isArabic ? 'وافق على' : 'approved',
    EditRequestStatus.rejected => isArabic ? 'رفض' : 'rejected',
    _ => isArabic ? 'طلب توضيح على' : 'asked to clarify',
  };

  /// One sentence: "<actor> <did what> <on which case>".
  String activityLine(ActivityEntry e) {
    final who = e.actorName;
    final code = e.caseCode;
    return switch (e.kind) {
      ActivityKind.caseCreated =>
        isArabic ? '$who سجّل الحالة $code' : '$who registered case $code',
      ActivityKind.statusChanged =>
        isArabic
            ? '$who غيّر حالة $code إلى «${e.status?.label(true) ?? ''}»'
            : '$who moved $code to "${e.status?.label(false) ?? ''}"',
      ActivityKind.casePublished =>
        isArabic
            ? '$who نشر الحالة $code للمتبرعين'
            : '$who published case $code to donors',
      ActivityKind.donationConfirmed =>
        isArabic
            ? '$who اعتمد تبرع ${_amount(e.amount)} لحالة $code'
            : '$who confirmed a ${_amount(e.amount)} donation to $code',
      ActivityKind.donationRejected =>
        isArabic
            ? '$who رفض تبرع ${_amount(e.amount)} لحالة $code'
            : '$who rejected a ${_amount(e.amount)} donation to $code',
      ActivityKind.aidRecorded =>
        isArabic
            ? '$who سجّل مساعدة ${e.aidType?.label(true) ?? ''}'
                  '${e.amount == null ? '' : ' بقيمة ${_amount(e.amount)}'} لحالة $code'
            : '$who recorded ${e.aidType?.label(false) ?? ''} aid'
                  '${e.amount == null ? '' : ' worth ${_amount(e.amount)}'} for $code',
      ActivityKind.staffAdded =>
        isArabic
            ? '$who أضاف ${e.subject} بصلاحية «${e.role?.label(true) ?? ''}»'
            : '$who added ${e.subject} as "${e.role?.label(false) ?? ''}"',
      ActivityKind.staffUpdated =>
        e.active == false
            ? (isArabic
                  ? '$who أوقف حساب ${e.subject}'
                  : '$who turned off ${e.subject}')
            : (isArabic
                  ? '$who عدّل ${e.subject}: «${e.role?.label(true) ?? ''}»'
                  : '$who updated ${e.subject}: "${e.role?.label(false) ?? ''}"'),
      ActivityKind.editRequestDecided =>
        isArabic
            ? '$who ${_decision(e.decision)} طلب تعديل ملف $code'
            : '$who ${_decision(e.decision)} the edit request on $code',
    };
  }
}
