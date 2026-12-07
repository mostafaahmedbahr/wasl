import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/cases_strings.dart';

/// Bilingual copy for managing a case after it is registered (docs v1.6):
/// editing it, moving its status, closing it and recording delivered aid.
extension CaseManageStringsX on AppStrings {
  // ---- Actions on the details screen ----
  String get caseEditAction => isArabic ? 'تعديل البيانات' : 'Edit details';
  String get caseStatusAction => isArabic ? 'تغيير الحالة' : 'Change status';
  String get caseMarkDeliveredAction =>
      isArabic ? 'تم توصيل المساعدة' : 'Aid delivered';
  String caseFundedBanner(String collected, String required) => isArabic
      ? 'المبلغ اكتمل: اتجمع $collected من $required جنيه. بعد تسليم المساعدة للأسرة اضغط «تم توصيل المساعدة»، وهيوصل إشعار للمتبرعين للحالة دي.'
      : 'Fully funded: $collected of $required EGP collected. Once the family has the aid, tap "Aid delivered" and this case\'s donors are notified.';
  String caseFundingLine(String collected, String required) => isArabic
      ? 'اتجمع $collected من $required جنيه من التبرعات المعتمدة.'
      : '$collected of $required EGP collected from confirmed donations.';

  // ---- Status ----
  String get caseStatusSheetTitle =>
      isArabic ? 'نقل الحالة إلى' : 'Move the case to';
  String caseStatusCurrent(String label) =>
      isArabic ? 'الحالة الآن: $label' : 'Now: $label';
  String caseStatusHint(CaseStatus status) => switch (status) {
    CaseStatus.underReview =>
      isArabic ? 'بدأت مراجعة الملف.' : 'The file is being reviewed.',
    CaseStatus.needsCompletion =>
      isArabic ? 'ناقصها بيانات أو مستندات.' : 'Data or documents are missing.',
    CaseStatus.accepted =>
      isArabic ? 'الأسرة مستحقة.' : 'The family is eligible.',
    CaseStatus.rejected =>
      isArabic
          ? 'الأسرة غير مستحقة. بتقفل الحالة.'
          : 'Not eligible. Closes the case.',
    CaseStatus.approved =>
      isArabic ? 'اعتماد صرف المساعدة.' : 'Aid is approved.',
    CaseStatus.completed =>
      isArabic
          ? 'المساعدة اتسلّمت. بتقفل الحالة وتخفيها من المتبرعين.'
          : 'Aid delivered. Closes the case and hides it from donors.',
    CaseStatus.archived =>
      isArabic
          ? 'حفظ الملف بدون متابعة. بتقفل الحالة.'
          : 'File kept without follow-up. Closes the case.',
    CaseStatus.newCase => '',
  };
  String caseStatusConfirmTitle(String label) =>
      isArabic ? 'نقل الحالة إلى «$label»؟' : 'Move the case to “$label”?';
  String get caseStatusClosesPublic => isArabic
      ? 'لو الحالة منشورة للمتبرعين، هتتقفل وتختفي ومش هتقبل تبرعات تاني.'
      : 'If the case is published, it closes, disappears from donors and stops taking donations.';
  String get caseStatusReason => isArabic ? 'السبب' : 'Reason';
  String get caseStatusReasonOptional =>
      isArabic ? 'ملاحظة (اختياري)' : 'Note (optional)';
  String caseStatusReasonInvalid(int min, int max) => isArabic
      ? 'اكتب سبب من $min لـ $max حرف'
      : 'Write a reason of $min–$max characters';
  String get caseStatusConfirm => isArabic ? 'تأكيد' : 'Confirm';
  String get caseStatusCancel => isArabic ? 'إلغاء' : 'Cancel';
  String caseStatusChangedToast(String label) =>
      isArabic ? 'الحالة بقت «$label».' : 'The case is now “$label”.';

  // ---- Edit ----
  String get caseEditTitle => isArabic ? 'تعديل بيانات الحالة' : 'Edit case';
  String get caseEditLocked => isArabic
      ? 'الاسم والرقم القومي وتاريخ الميلاد والمستندات مش بتتعدّل من هنا.'
      : 'Name, national ID, birth date and documents cannot be edited here.';
  String get caseEditContactTitle => isArabic ? 'التواصل' : 'Contact';
  String get caseEditSave => isArabic ? 'حفظ التعديلات' : 'Save changes';
  String get caseEditSavedToast =>
      isArabic ? 'تم حفظ تعديلات الحالة.' : 'Case changes saved.';
  String get caseEditInvalid => isArabic
      ? 'راجع الحقول المعلّمة بالأحمر.'
      : 'Check the fields marked in red.';

  // ---- Aid records ----
  String get aidTitle => isArabic ? 'سجل المساعدات' : 'Aid delivered';
  String get aidAdd => isArabic ? 'تسجيل مساعدة' : 'Record aid';
  String get aidEmpty => isArabic
      ? 'لسه مفيش مساعدات متسجّلة للحالة دي.'
      : 'No aid recorded for this case yet.';
  String get aidLoadFailed => isArabic
      ? 'تعذّر تحميل سجل المساعدات.'
      : 'Could not load the aid record.';
  String aidTotal(String value) =>
      isArabic ? 'إجمالي المسلَّم: $value جنيه' : 'Total delivered: $value EGP';
  String get aidCorrect => isArabic ? 'تصحيح' : 'Correct';
  String get aidCorrected => isArabic ? 'مُصحَّح' : 'Corrected';
  String get aidCorrection => isArabic ? 'تصحيح لسجل سابق' : 'Correction';
  String aidBy(String name) => isArabic ? 'سجّلها: $name' : 'Recorded by $name';
  String get aidProof => isArabic ? 'الإثبات' : 'Proof';

  String get aidFormTitle => isArabic ? 'تسجيل مساعدة' : 'Record aid';
  String get aidFormCorrectTitle =>
      isArabic ? 'تصحيح سجل مساعدة' : 'Correct an aid record';
  String get aidFormCorrectHint => isArabic
      ? 'السجل القديم مش بيتمسح؛ هيظهر «مُصحَّح» والسجل ده مكانه.'
      : 'The old record stays and shows as corrected; this one replaces it.';
  String get aidFieldType => isArabic ? 'نوع المساعدة' : 'Aid type';
  String get aidFieldValue => isArabic ? 'القيمة (جنيه)' : 'Value (EGP)';
  String get aidFieldQuantity => isArabic ? 'الكمية' : 'Quantity';
  String get aidFieldDate => isArabic ? 'تاريخ التسليم' : 'Delivery date';
  String get aidFieldMethod => isArabic ? 'طريقة التسليم' : 'Delivery method';
  String get aidFieldNotes =>
      isArabic ? 'ملاحظات (اختياري)' : 'Notes (optional)';
  String get aidFieldProof =>
      isArabic ? 'صورة الإثبات (اختياري)' : 'Proof photo (optional)';
  String get aidPickProof => isArabic ? 'اختيار صورة' : 'Choose a photo';
  String get aidImagePickFailed => isArabic
      ? 'تعذّر فتح الصورة. جرّب صورة تانية.'
      : 'Could not open the photo. Try another one.';
  String get aidRemoveProof => isArabic ? 'إزالة الصورة' : 'Remove photo';
  String get aidValueOrQuantity =>
      isArabic ? 'اكتب القيمة أو الكمية' : 'Enter the value or the quantity';
  String get aidNumberInvalid =>
      isArabic ? 'اكتب رقم أكبر من صفر' : 'Enter a number above zero';
  String get aidDateRequired =>
      isArabic ? 'اختار تاريخ التسليم' : 'Choose the delivery date';
  String get aidSave => isArabic ? 'حفظ' : 'Save';
  String get aidSavedToast => isArabic ? 'تم تسجيل المساعدة.' : 'Aid recorded.';

  // ---- Errors ----
  String caseManageError(String? code) => switch (code) {
    'case_changed' =>
      isArabic
          ? 'الحالة اتعدّلت من مكان تاني. حدّث الصفحة وحاول تاني.'
          : 'The case changed elsewhere. Refresh and try again.',
    'status_not_allowed' =>
      isArabic
          ? 'الانتقال ده مش مسموح من الحالة الحالية.'
          : 'That move is not allowed from the current status.',
    'status_change_failed' =>
      isArabic
          ? 'تعذّر تغيير الحالة. حاول تاني.'
          : 'Could not change the status. Try again.',
    'case_update_failed' =>
      isArabic
          ? 'تعذّر حفظ التعديلات. حاول تاني.'
          : 'Could not save the changes. Try again.',
    'aid_save_failed' =>
      isArabic
          ? 'تعذّر تسجيل المساعدة. حاول تاني.'
          : 'Could not record the aid. Try again.',
    'aid_load_failed' => aidLoadFailed,
    _ => casesError(code),
  };
}
