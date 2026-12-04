import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/cases_strings.dart';

/// Bilingual copy for a charity's donation review (docs/05-user-flows.md §7).
extension DonationsStringsX on AppStrings {
  String get donationReviewTitle =>
      isArabic ? 'مراجعة التبرعات' : 'Donation review';
  String donationReviewSubtitle(int? pending) => isArabic
      ? (pending == null
            ? 'راجع إيصالات المتبرعين واعتمدها أو ارفضها'
            : pending == 0
            ? 'لا توجد تبرعات بانتظار المراجعة'
            : 'بانتظار المراجعة: $pending')
      : (pending == null
            ? 'Check donor receipts, then confirm or reject them'
            : pending == 0
            ? 'No donations waiting for review'
            : 'Waiting for review: $pending');
  String get donationActionLabel => isArabic ? 'التبرعات' : 'Donations';

  String get donationTabPending => isArabic ? 'بانتظار المراجعة' : 'Pending';
  String get donationTabConfirmed => isArabic ? 'معتمدة' : 'Confirmed';
  String get donationTabRejected => isArabic ? 'مرفوضة' : 'Rejected';
  String get donationStatusCancelled => isArabic ? 'ملغاة' : 'Cancelled';

  String donationEmpty(String tab) => switch (tab) {
    'pending_review' =>
      isArabic
          ? 'لا توجد تبرعات بانتظار المراجعة. أي إيصال يرفعه متبرع لحالة من حالاتك يظهر هنا.'
          : 'Nothing to review. Receipts donors upload for your cases show up here.',
    'confirmed' =>
      isArabic
          ? 'لم تعتمد أي تبرع بعد.'
          : 'You have not confirmed any donation yet.',
    _ => isArabic ? 'لا توجد تبرعات مرفوضة.' : 'No rejected donations.',
  };

  String donationLoadedTotal(String amount) =>
      isArabic ? 'إجمالي المعروض: $amount' : 'Total shown: $amount';

  String donationAmount(String amount, String currency) => isArabic
      ? '$amount ${currency == 'EGP' ? 'ج.م' : currency}'
      : '$amount $currency';

  String get donationAnonymous => isArabic ? 'متبرع' : 'Donor';
  String get donationCase => isArabic ? 'الحالة' : 'Case';
  String get donationSentOn => isArabic ? 'أُرسل في' : 'Sent on';
  String get donationReviewedOn => isArabic ? 'رُوجع في' : 'Reviewed on';
  String get donationDonorNote => isArabic ? 'ملاحظة المتبرع' : 'Donor note';
  String get donationRejectReasonLabel =>
      isArabic ? 'سبب الرفض' : 'Rejection reason';
  String get donationViewReceipt => isArabic ? 'عرض الإيصال' : 'View receipt';
  String get donationNoReceipt =>
      isArabic ? 'لا توجد صورة إيصال' : 'No receipt image';
  String get donationReceiptTitle => isArabic ? 'إيصال الدفع' : 'Receipt';
  String get donationReceiptFailed => isArabic
      ? 'تعذّر تحميل صورة الإيصال.'
      : 'Could not load the receipt image.';
  String get donationOpenCase => isArabic ? 'فتح الحالة' : 'Open case';

  String get donationConfirm => isArabic ? 'اعتماد' : 'Confirm';
  String get donationReject => isArabic ? 'رفض' : 'Reject';
  String get donationCancel => isArabic ? 'إلغاء' : 'Cancel';

  String get donationConfirmTitle =>
      isArabic ? 'اعتماد التبرع؟' : 'Confirm this donation?';
  String donationConfirmBody(String amount, String caseCode) => isArabic
      ? 'تأكد أن المبلغ وصل فعلاً حسب الإيصال. سيُضاف $amount إلى المتحصّل للحالة $caseCode، ولا يمكن التراجع عن الاعتماد.'
      : 'Make sure the money arrived as the receipt shows. $amount will be added to what case $caseCode has collected, and this cannot be undone.';

  String get donationRejectTitle =>
      isArabic ? 'رفض التبرع' : 'Reject this donation';
  String get donationRejectBody => isArabic
      ? 'اكتب السبب ليعرفه المتبرع (مثلاً: الإيصال غير واضح، أو المبلغ لم يصل). لا يمكن التراجع عن الرفض.'
      : 'Say why, so the donor knows (for example: the receipt is unclear, or the money did not arrive). This cannot be undone.';
  String get donationRejectHint =>
      isArabic ? 'سبب الرفض' : 'Reason for rejecting';
  String donationRejectReasonInvalid(int min, int max) => isArabic
      ? 'اكتب سبباً من $min إلى $max حرف.'
      : 'Write a reason of $min to $max characters.';

  String donationConfirmedToast(String amount) => isArabic
      ? 'تم اعتماد التبرع وإضافة $amount للحالة.'
      : 'Donation confirmed; $amount added to the case.';
  String get donationRejectedToast =>
      isArabic ? 'تم رفض التبرع.' : 'Donation rejected.';

  String donationError(String? code) => switch (code) {
    'already_reviewed' =>
      isArabic
          ? 'تمت مراجعة هذا التبرع بالفعل. تم تحديث القائمة.'
          : 'This donation was already reviewed. The list was refreshed.',
    'donation_not_found' =>
      isArabic ? 'التبرع غير موجود.' : 'This donation no longer exists.',
    'invalid_reject_reason' => donationRejectReasonInvalid(3, 300),
    'permission_denied' =>
      isArabic
          ? 'لا تملك صلاحية مراجعة هذا التبرع. يراجعه فقط الجمعية صاحبة الحالة.'
          : 'You may not review this donation. Only the charity that owns the case can.',
    'donation_review_failed' =>
      isArabic
          ? 'تعذّر حفظ القرار. تأكد من الاتصال وحاول مجدداً.'
          : 'Could not save the decision. Check the connection and try again.',
    'donations_load_failed' =>
      isArabic
          ? 'تعذّر تحميل التبرعات. تأكد من الاتصال وحاول مجدداً.'
          : 'Could not load the donations. Check the connection and try again.',
    _ => casesError(code),
  };
}
