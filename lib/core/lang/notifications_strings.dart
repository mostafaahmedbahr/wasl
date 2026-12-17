import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/in_kind_strings.dart';
import 'package:wasl/core/notifications/data/models/app_notification.dart';
import 'package:wasl/core/utils/money_format.dart';

/// Bilingual copy for the notification center and system alerts.
extension NotificationsStringsX on AppStrings {
  String get notificationsTitle => isArabic ? 'الإشعارات' : 'Notifications';
  String get notificationsEmpty => isArabic
      ? 'لا توجد إشعارات بعد. هنبلغك هنا أول ما يحصل جديد.'
      : 'No notifications yet. New activity shows up here.';
  String get notificationsMarkAllRead =>
      isArabic ? 'تحديد الكل كمقروء' : 'Mark all as read';
  String get notificationsClear => isArabic ? 'مسح الكل' : 'Clear all';
  String get notificationsDeliveryNote => isArabic
      ? 'تصلك التنبيهات والتطبيق مفتوح أو شغّال في الخلفية.'
      : 'Alerts arrive while the app is open or running in the background.';
  String notificationsUnread(int count) =>
      isArabic ? '$count غير مقروء' : '$count unread';

  String _money(num? amount) => isArabic
      ? '${formatMoney(amount ?? 0)} ج.م'
      : 'EGP ${formatMoney(amount ?? 0)}';

  String _case(AppNotification n) {
    final label = n.caseTitle?.isNotEmpty ?? false ? n.caseTitle! : n.caseCode;
    return label == null || label.isEmpty ? '' : label;
  }

  String _note(AppNotification n) {
    final note = n.reason;
    return note == null || note.isEmpty ? '' : ': $note';
  }

  String notificationTitle(AppNotification n) => switch (n.kind) {
    AppNotificationKind.newDonation =>
      isArabic ? 'تبرع جديد بانتظار المراجعة' : 'New donation to review',
    AppNotificationKind.donationConfirmed =>
      isArabic ? 'تم اعتماد تبرعك' : 'Your donation was confirmed',
    AppNotificationKind.donationRejected =>
      isArabic ? 'تعذّر اعتماد تبرعك' : 'Your donation was not confirmed',
    AppNotificationKind.caseCompleted =>
      isArabic ? 'تم توصيل المساعدة 🎉' : 'The aid was delivered 🎉',
    AppNotificationKind.charityApproved =>
      isArabic ? 'تم اعتماد الجمعية' : 'Your charity is approved',
    AppNotificationKind.charityRejected =>
      isArabic ? 'لم يتم اعتماد الجمعية' : 'Your charity was not approved',
    AppNotificationKind.editRequestReceived =>
      isArabic ? 'طلب تعديل جديد' : 'New edit request',
    AppNotificationKind.editRequestApproved =>
      isArabic ? 'تمت الموافقة على طلب التعديل' : 'Edit request approved',
    AppNotificationKind.editRequestRejected =>
      isArabic ? 'تم رفض طلب التعديل' : 'Edit request rejected',
    AppNotificationKind.editRequestClarification =>
      isArabic ? 'طلب توضيح على طلب التعديل' : 'Clarification requested',
    AppNotificationKind.inKindNew => inKindNotifyNewTitle,
    AppNotificationKind.inKindClaimed => inKindNotifyClaimedTitle,
    AppNotificationKind.inKindReceived => inKindNotifyReceivedTitle,
  };

  String notificationBody(AppNotification n) {
    final caseLabel = _case(n);
    final onCase = caseLabel.isEmpty
        ? ''
        : (isArabic ? ' لحالة «$caseLabel»' : ' for "$caseLabel"');
    return switch (n.kind) {
      AppNotificationKind.newDonation =>
        isArabic
            ? 'متبرع رفع إيصال بقيمة ${_money(n.amount)}$onCase. راجعه واعتمده.'
            : 'A donor uploaded a ${_money(n.amount)} receipt$onCase. Review it.',
      AppNotificationKind.donationConfirmed =>
        isArabic
            ? 'الجمعية اعتمدت تبرعك بقيمة ${_money(n.amount)}$onCase. شكراً لك!'
            : 'The charity confirmed your ${_money(n.amount)} donation$onCase. Thank you!',
      AppNotificationKind.donationRejected =>
        isArabic
            ? 'تبرعك بقيمة ${_money(n.amount)}$onCase لم يُعتمد'
                  '${n.reason == null ? '' : ': ${n.reason}'}'
            : 'Your ${_money(n.amount)} donation$onCase was not confirmed'
                  '${n.reason == null ? '' : ': ${n.reason}'}',
      AppNotificationKind.caseCompleted =>
        isArabic
            ? 'الجمعية سلّمت المساعدة$onCase وقفلت الحالة. تبرعك وصل لأصحابه، شكراً لك!'
            : 'The charity delivered the aid$onCase and closed the case. '
                  'Your donation reached the family. Thank you!',
      AppNotificationKind.charityApproved =>
        isArabic
            ? 'تقدر دلوقتي تنشر الحالات للمتبرعين وتستقبل التبرعات.'
            : 'You can now publish cases to donors and receive donations.',
      AppNotificationKind.charityRejected =>
        isArabic
            ? 'تواصل مع إدارة التطبيق لمراجعة بيانات الجمعية.'
            : 'Contact the app administration to review your details.',
      AppNotificationKind.editRequestReceived =>
        isArabic
            ? '${n.caseTitle ?? 'جمعية أخرى'} طلبت تصحيح ملف ${n.caseCode ?? ''}. راجعه ورد عليه.'
            : '${n.caseTitle ?? 'Another charity'} asked to correct file ${n.caseCode ?? ''}. Review and answer it.',
      AppNotificationKind.editRequestApproved =>
        isArabic
            ? 'الجمعية المالكة وافقت على طلبك لملف ${n.caseCode ?? ''}${_note(n)}'
            : 'The owning charity approved your request on file ${n.caseCode ?? ''}${_note(n)}',
      AppNotificationKind.editRequestRejected =>
        isArabic
            ? 'طلبك لملف ${n.caseCode ?? ''} اترفض${_note(n)}'
            : 'Your request on file ${n.caseCode ?? ''} was rejected${_note(n)}',
      AppNotificationKind.editRequestClarification =>
        isArabic
            ? 'الجمعية المالكة محتاجة توضيح لطلبك على ملف ${n.caseCode ?? ''}${_note(n)}. ابعت نسخة جديدة.'
            : 'The owning charity needs more detail on file ${n.caseCode ?? ''}${_note(n)}. Send a new version.',
      AppNotificationKind.inKindNew => inKindNotifyNewBody(caseLabel),
      AppNotificationKind.inKindClaimed => inKindNotifyClaimedBody(
        caseLabel,
        n.orgName,
      ),
      AppNotificationKind.inKindReceived => inKindNotifyReceivedBody(caseLabel),
    };
  }
}
