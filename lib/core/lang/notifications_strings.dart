import 'package:wasl/core/lang/app_strings.dart';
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
    };
  }
}
