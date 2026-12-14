import 'package:wasl/core/lang/app_strings.dart';

/// Bilingual copy for edit requests between charities (docs v1.8).
extension EditRequestsStringsX on AppStrings {
  String get editRequestsTitle => isArabic ? 'طلبات التعديل' : 'Edit requests';
  String get editRequestsSubtitle => isArabic
      ? 'تصحيحات بين الجمعيات على ملفات الأسر'
      : 'Corrections between charities on family files';
  String get editRequestsAdminTitle =>
      isArabic ? 'طلبات تعديل متأخرة' : 'Overdue edit requests';
  String get editRequestsAdminSubtitle => isArabic
      ? 'طلبات لم ترد عليها الجمعية المالكة خلال 72 ساعة'
      : 'Requests the owning charity left unanswered for 72 hours';
  String get editRequestsIncoming => isArabic ? 'واردة' : 'Incoming';
  String get editRequestsSent => isArabic ? 'مرسلة' : 'Sent';
  String get editRequestsIncomingEmpty => isArabic
      ? 'لا توجد طلبات تعديل على ملفات جمعيتك.'
      : 'No edit requests on your charity’s files.';
  String get editRequestsSentEmpty => isArabic
      ? 'لم ترسل جمعيتك أي طلب تعديل بعد.'
      : 'Your charity has not sent any edit request yet.';
  String get editRequestsOverdueEmpty =>
      isArabic ? 'لا توجد طلبات متأخرة.' : 'No overdue requests.';

  String get editRequestsMoreHint => isArabic
      ? 'الطلبات الواردة من الجمعيات الأخرى والمرسلة منك'
      : 'Requests from other charities and those you sent';
  String get editRequestsAdminMoreHint => isArabic
      ? 'قرار الإدارة بعد مرور 72 ساعة بدون رد'
      : 'Admin decision after 72 hours without an answer';

  String editRequestFrom(String org) => isArabic ? 'من: $org' : 'From: $org';
  String editRequestCase(String code) => isArabic ? 'ملف $code' : 'File $code';
  String get editRequestNoteLabel =>
      isArabic ? 'التعديل المطلوب' : 'Requested correction';
  String get editRequestReasonLabel => isArabic ? 'السبب' : 'Reason';
  String get editRequestDecisionLabel =>
      isArabic ? 'رد الجمعية المالكة' : 'Owner’s answer';
  String get editRequestAdminDecisionLabel =>
      isArabic ? 'قرار إدارة التطبيق' : 'App admin decision';
  String get editRequestResubmitted =>
      isArabic ? 'نسخة جديدة بعد طلب توضيح' : 'New version after clarification';
  String get editRequestOverdue =>
      isArabic ? 'متأخر أكثر من 72 ساعة' : 'Overdue (over 72 hours)';

  String get editRequestApprove => isArabic ? 'موافقة' : 'Approve';
  String get editRequestReject => isArabic ? 'رفض' : 'Reject';
  String get editRequestClarify => isArabic ? 'طلب توضيح' : 'Ask to clarify';
  String get editRequestOpenCase => isArabic ? 'فتح الحالة' : 'Open case';
  String get editRequestResubmit =>
      isArabic ? 'إرسال نسخة جديدة' : 'Send a new version';
  String get editRequestApproveHint => isArabic
      ? 'بعد الموافقة عدّل بيانات الحالة بنفسك من صفحتها.'
      : 'After approving, apply the correction from the case page.';

  String editRequestDecisionTitle(bool reject) => reject
      ? (isArabic ? 'رفض الطلب' : 'Reject request')
      : (isArabic ? 'طلب توضيح' : 'Ask for clarification');
  String get editRequestDecisionBody => isArabic
      ? 'اكتب ملاحظة تظهر للجمعية التي أرسلت الطلب.'
      : 'Write a note the requesting charity will see.';
  String get editRequestDecisionHint => isArabic ? 'الملاحظة' : 'Note';
  String get editRequestApproveTitle =>
      isArabic ? 'الموافقة على الطلب' : 'Approve request';
  String get editRequestApproveNoteHint =>
      isArabic ? 'ملاحظة (اختياري)' : 'Note (optional)';
  String get editRequestSend => isArabic ? 'إرسال' : 'Send';
  String get editRequestCancel => isArabic ? 'إلغاء' : 'Cancel';
  String editRequestNoteLength(int min, int max) => isArabic
      ? 'اكتب من $min إلى $max حرف.'
      : 'Write $min to $max characters.';

  String get editRequestFormTitle => isArabic ? 'طلب تعديل' : 'Request an edit';
  String editRequestFormIntro(String code) => isArabic
      ? 'الملف $code مسجّل لدى جمعية أخرى ولا يمكنك تعديله. اكتب التصحيح المطلوب وسببه، وستراجعه الجمعية المالكة. إذا لم ترد خلال 72 ساعة يصل الطلب لإدارة التطبيق.'
      : 'File $code belongs to another charity, so you cannot edit it. Describe the correction and why; the owning charity reviews it. Without an answer in 72 hours it goes to the app admin.';
  String get editRequestFormNoteHint => isArabic
      ? 'مثال: رقم التليفون الصحيح 010… أو الأسرة انتقلت إلى …'
      : 'E.g. the correct phone is 010… or the family moved to …';
  String get editRequestFormParent => isArabic
      ? 'رد الجمعية المالكة على طلبك السابق:'
      : 'The owner’s answer to your previous request:';
  String get editRequestSent => isArabic
      ? 'تم إرسال الطلب للجمعية المالكة.'
      : 'Request sent to the owning charity.';
  String get editRequestDecided =>
      isArabic ? 'تم حفظ القرار.' : 'Decision saved.';

  String get addCaseOtherOrgFound => isArabic
      ? 'هذه الأسرة مسجّلة لدى جمعية أخرى.'
      : 'This family is registered with another charity.';
  String get addCaseOtherOrgHint => isArabic
      ? 'لا يمكنك رؤية ملفها. إذا كانت بياناتها تحتاج تصحيحاً، اطلب التعديل من الجمعية المالكة.'
      : 'You cannot see its file. If its details need a correction, ask the owning charity.';
  String get addCaseRequestEdit => isArabic ? 'طلب تعديل' : 'Request an edit';

  String dashboardEditRequests(int count) => isArabic
      ? (count == 1
            ? 'طلب تعديل بانتظار قرارك'
            : '$count طلبات تعديل بانتظار قرارك')
      : (count == 1
            ? '1 edit request awaits your decision'
            : '$count edit requests await your decision');
  String get dashboardEditRequestsHint => isArabic
      ? 'جمعيات أخرى تطلب تصحيح بيانات في ملفاتك.'
      : 'Other charities ask to correct details in your files.';

  String editRequestError(String? code) => switch (code) {
    'already_decided' =>
      isArabic
          ? 'تم اتخاذ قرار في هذا الطلب بالفعل.'
          : 'This request was already decided.',
    'permission_denied' =>
      isArabic
          ? 'غير مسموح. طلب التعديل متاح للجمعيات المعتمدة فقط، والقرار للجمعية المالكة (أو الإدارة بعد 72 ساعة).'
          : 'Not allowed. Only approved charities send requests; the owner decides (or the admin after 72 hours).',
    'not_signed_in' => isArabic ? 'سجّل الدخول أولاً.' : 'Sign in first.',
    'not_org_member' =>
      isArabic
          ? 'حسابك غير مرتبط بجمعية.'
          : 'Your account is not linked to a charity.',
    'firebase_unavailable' =>
      isArabic
          ? 'الخدمة غير متاحة على هذا الجهاز.'
          : 'The service is not available on this device.',
    'edit_request_send_failed' =>
      isArabic
          ? 'تعذّر إرسال الطلب. حاول مجدداً.'
          : 'Could not send the request. Try again.',
    'edit_request_decide_failed' =>
      isArabic
          ? 'تعذّر حفظ القرار. حاول مجدداً.'
          : 'Could not save the decision. Try again.',
    _ =>
      isArabic
          ? 'تعذّر تحميل طلبات التعديل. تأكد من الاتصال وحاول مجدداً.'
          : 'Could not load edit requests. Check your connection and try again.',
  };
}
