import 'package:wasl/core/catalog/egypt_locations.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/cases_strings.dart';

/// Bilingual copy for publishing a case and the donor's side: browsing,
/// donating with a receipt and «my donations» (docs v1.5).
extension PublicCasesStringsX on AppStrings {
  // ---- Publishing (charity) ----
  String get publishAction =>
      isArabic ? 'النشر للمتبرعين' : 'Publish to donors';
  String get publishEditAction =>
      isArabic ? 'تعديل النشر للمتبرعين' : 'Edit what donors see';
  String get publishTitle => isArabic ? 'النشر للمتبرعين' : 'Publish to donors';
  String get publishIntro => isArabic
      ? 'المتبرع يرى العنوان والقصة والمبلغ وبيانات الدفع فقط. لا يرى اسم الأسرة ولا أرقامها ولا عنوانها.'
      : 'Donors see only the title, story, amount and payment details — never the family\'s name, numbers or address.';
  String get publishNotApproved => isArabic
      ? 'النشر للمتبرعين يتاح بعد اعتماد الجمعية من إدارة التطبيق.'
      : 'Publishing to donors opens once the app admin approves your charity.';
  String get publishFieldTitle =>
      isArabic ? 'عنوان الحالة للمتبرعين' : 'Title for donors';
  String get publishFieldStory => isArabic ? 'قصة الحالة' : 'Story';
  String get publishStoryHelper => isArabic
      ? 'بدون أسماء أو أرقام تليفون أو رقم قومي أو عنوان تفصيلي.'
      : 'No names, phone numbers, ID numbers or detailed address.';
  String get publishFieldCategory => isArabic ? 'نوع الاحتياج' : 'Need type';
  String get publishFieldAmount =>
      isArabic ? 'المبلغ المطلوب (ج.م)' : 'Amount needed (EGP)';
  String get publishFieldPaymentNote => isArabic
      ? 'تعليمات دفع إضافية (اختياري)'
      : 'Extra payment instructions (optional)';
  String get publishPaymentNoteHint => isArabic
      ? 'مثلاً: إنستاباي أو رقم محفظة'
      : 'For example: InstaPay or a wallet number';
  String get publishPaymentFromProfile => isArabic
      ? 'بيانات البنك من ملف الجمعية'
      : 'Bank details from your profile';
  String get publishNoBank => isArabic
      ? 'لا توجد بيانات بنك في ملف الجمعية. اكتب طريقة الدفع في التعليمات.'
      : 'Your profile has no bank details. Write how to pay in the instructions.';
  String publishLength(int min, int max) =>
      isArabic ? 'من $min إلى $max حرف.' : 'Between $min and $max characters.';
  String get publishAmountInvalid =>
      isArabic ? 'اكتب مبلغاً أكبر من صفر.' : 'Enter an amount above zero.';
  String get publishPaymentRequired => isArabic
      ? 'أضف طريقة للدفع: بيانات بنك في ملف الجمعية أو تعليمات هنا.'
      : 'Add a way to pay: bank details in your profile or instructions here.';
  String get publishSubmit => isArabic ? 'نشر الحالة' : 'Publish';
  String get publishSave => isArabic ? 'حفظ التعديلات' : 'Save changes';
  String get publishPause =>
      isArabic ? 'إيقاف التبرعات مؤقتاً' : 'Pause donations';
  String get publishResume => isArabic ? 'استئناف النشر' : 'Resume donations';
  String get publishStatusLive =>
      isArabic ? 'منشورة وتستقبل تبرعات' : 'Live and accepting donations';
  String get publishStatusPaused => isArabic
      ? 'موقوفة مؤقتاً — لا تظهر للمتبرعين'
      : 'Paused — hidden from donors';
  String get publishedToast => isArabic
      ? 'تم نشر الحالة للمتبرعين.'
      : 'The case is now visible to donors.';
  String get publishUpdatedToast =>
      isArabic ? 'تم حفظ التعديلات.' : 'Changes saved.';
  String get publishPausedToast =>
      isArabic ? 'تم إيقاف التبرعات مؤقتاً.' : 'Donations paused.';
  String get publishResumedToast =>
      isArabic ? 'الحالة منشورة من جديد.' : 'The case is live again.';
  String publishError(String? code) => switch (code) {
    'charity_not_approved' => publishNotApproved,
    'permission_denied' =>
      isArabic
          ? 'لا تملك صلاحية نشر هذه الحالة. تأكد أن الجمعية معتمدة وأن الحالة تابعة لها.'
          : 'You may not publish this case. Check your charity is approved and owns it.',
    'publish_failed' =>
      isArabic
          ? 'تعذّر حفظ النشر. تأكد من الاتصال وحاول مجدداً.'
          : 'Could not save. Check the connection and try again.',
    _ => casesError(code),
  };

  // ---- Browsing (donor) ----
  String get publicCasesTitle =>
      isArabic ? 'حالات تحتاج دعمك' : 'Cases to support';
  String publicCasesSubtitle(int count) => isArabic
      ? (count == 0 ? 'لا توجد حالات منشورة الآن' : 'حالات منشورة: $count')
      : (count == 0
            ? 'No published cases right now'
            : '$count published cases');
  String get publicCasesEmpty => isArabic
      ? 'لا توجد حالات منشورة الآن. ارجع قريباً.'
      : 'No published cases right now. Check back soon.';
  String get publicCasesNoResults =>
      isArabic ? 'لا توجد حالات بهذه التصفية' : 'No cases match this filter';
  String get publicCasesAllTypes => isArabic ? 'كل الأنواع' : 'All types';
  String get publicCasesAllGovernorates =>
      isArabic ? 'كل المحافظات' : 'All governorates';
  String publicCasesCollected(String collected, String required) => isArabic
      ? 'تم جمع $collected من $required'
      : '$collected raised of $required';
  String publicCasesRemaining(String amount) =>
      isArabic ? 'المتبقي $amount' : '$amount to go';
  String get publicCasesFunded =>
      isArabic ? 'تم توفير الاحتياج' : 'Fully funded';
  String get publicCaseDetailsTitle => isArabic ? 'تفاصيل الحالة' : 'Case';
  String get publicCaseStory => isArabic ? 'القصة' : 'Story';
  String get publicCaseCharity => isArabic ? 'الجمعية المسؤولة' : 'Charity';
  String get publicCaseHowToPay => isArabic ? 'طريقة الدفع' : 'How to pay';
  String get publicCaseBank => isArabic ? 'البنك' : 'Bank';
  String get publicCaseAccount => isArabic ? 'رقم الحساب' : 'Account number';
  String get publicCaseAccountCopied =>
      isArabic ? 'تم نسخ رقم الحساب' : 'Account number copied';
  String get publicCaseSteps => isArabic
      ? '١. حوّل المبلغ بالطريقة الموضحة.\n٢. اضغط «تبرّع» وارفع صورة الإيصال.\n٣. الجمعية تراجع الإيصال، ويتحرك الشريط بعد الاعتماد.'
      : '1. Send the money as shown.\n2. Tap “Donate” and upload the receipt.\n3. The charity checks it; the bar moves once confirmed.';
  String get publicCaseDonate => isArabic ? 'تبرّع' : 'Donate';
  String get publicCaseClosed => isArabic
      ? 'الحالة اتقفلت، شكراً لكل من ساهم.'
      : 'This case is closed. Thank you to everyone who helped.';
  String get publicCaseCompleted => isArabic
      ? 'تم توصيل المساعدة للأسرة 🎉 شكراً لكل من ساهم.'
      : 'The aid reached the family 🎉 Thank you to everyone who helped.';
  String get publishClosed => isArabic
      ? 'الحالة اتقفلت، فنسختها المنشورة اتقفلت كمان ومش بتظهر للمتبرعين.'
      : 'The case is closed, so its public copy is closed and hidden from donors.';
  String get publicCasePaused => isArabic
      ? 'الجمعية أوقفت التبرعات لهذه الحالة مؤقتاً.'
      : 'The charity paused donations to this case.';
  String location(String governorateId, String areaId) {
    final governorate = EgyptLocations.governorate(governorateId);
    final city = EgyptLocations.city(governorateId, areaId);
    return [
      if (governorate != null) governorate.label(isArabic),
      if (city != null) city.label(isArabic),
    ].join(isArabic ? '، ' : ', ');
  }

  // ---- Donating (donor) ----
  String get donateTitle => isArabic ? 'تبرّع للحالة' : 'Donate';
  String get donateAmount =>
      isArabic ? 'المبلغ المحوّل (ج.م)' : 'Amount sent (EGP)';
  String get donateAmountInvalid =>
      isArabic ? 'اكتب المبلغ الذي حوّلته.' : 'Enter the amount you sent.';
  String get donateReceipt => isArabic ? 'صورة الإيصال' : 'Receipt image';
  String get donateReceiptPick =>
      isArabic ? 'اختر صورة الإيصال' : 'Choose the receipt image';
  String get donateReceiptChange => isArabic ? 'تغيير الصورة' : 'Change image';
  String get donateReceiptRequired =>
      isArabic ? 'صورة الإيصال مطلوبة.' : 'The receipt image is required.';
  String get donateNote =>
      isArabic ? 'ملاحظة للجمعية (اختياري)' : 'Note to the charity (optional)';
  String donateNameShown(String name) => isArabic
      ? 'سيظهر اسمك للجمعية: $name'
      : 'The charity will see your name: $name';
  String get donateNameHidden => isArabic
      ? 'سيظهر للجمعية «متبرع» بدل اسمك (حسب إعدادك).'
      : 'The charity will see “Donor” instead of your name (your setting).';
  String get donateSubmit => isArabic ? 'إرسال الإيصال' : 'Send receipt';
  String get donateSending =>
      isArabic ? 'جارٍ رفع الإيصال…' : 'Uploading receipt…';
  String get donateSentToast => isArabic
      ? 'تم إرسال تبرعك. الجمعية ستراجع الإيصال قريباً.'
      : 'Donation sent. The charity will check the receipt soon.';
  String get donateImagePickFailed =>
      isArabic ? 'تعذّر اختيار الصورة.' : 'Could not pick the image.';
  String donateError(String? code) => switch (code) {
    'receipt_used' =>
      isArabic
          ? 'هذا الإيصال مرفوع من قبل. ارفع إيصال التحويل الجديد.'
          : 'This receipt was already used. Upload the new transfer receipt.',
    'case_not_accepting' => publicCasePaused,
    'permission_denied' =>
      isArabic
          ? 'تعذّر إرسال التبرع. الحالة قد تكون أُوقفت، أو الإيصال مستخدم.'
          : 'Could not send. The case may be paused, or the receipt already used.',
    'cloudinary_not_configured' =>
      isArabic
          ? 'رفع الصور غير مُعدّ في هذا الإصدار. شغّل التطبيق بـ --dart-define-from-file=dart_defines.json.'
          : 'Image upload is not set up in this build. Run the app with --dart-define-from-file=dart_defines.json.',
    'cloudinary_preset_invalid' =>
      isArabic
          ? 'إعدادات رفع الصور غير صحيحة (اسم الحساب أو الـ preset).'
          : 'Image upload settings are wrong (cloud name or preset).',
    'cloudinary_file_too_large' =>
      isArabic ? 'الصورة كبيرة جداً.' : 'The image is too large.',
    'cloudinary_network' =>
      isArabic
          ? 'تعذّر رفع الصورة. تأكد من الاتصال.'
          : 'Upload failed. Check the connection.',
    'donation_submit_failed' || 'cloudinary_upload_failed' =>
      isArabic
          ? 'تعذّر إرسال التبرع. حاول مجدداً.'
          : 'Could not send the donation. Try again.',
    _ => casesError(code),
  };

  // ---- My donations (donor) ----
  String get myDonationsTitle => isArabic ? 'تبرعاتي' : 'My donations';
  String myDonationsSubtitle(int count) => isArabic
      ? (count == 0 ? 'لم ترسل تبرعات بعد' : 'عدد التبرعات: $count')
      : (count == 0 ? 'No donations yet' : '$count donations');
  String get myDonationsEmpty => isArabic
      ? 'لم ترسل أي تبرع بعد. اختر حالة من تبويب «الحالات».'
      : 'No donations yet. Pick a case from the “Cases” tab.';
  String get myDonationsPending => isArabic ? 'قيد المراجعة' : 'Under review';
  String get myDonationsConfirmed => isArabic ? 'معتمد' : 'Confirmed';
  String get myDonationsCaseDelivered => isArabic
      ? 'تم توصيل المساعدة لأصحاب الحالة. شكراً لمساهمتك!'
      : 'The aid reached the family. Thank you for helping!';
  String get myDonationsRejected => isArabic ? 'مرفوض' : 'Rejected';
  String get myDonationsCancelled => isArabic ? 'ملغى' : 'Cancelled';
  String myDonationsConfirmedTotal(String amount) =>
      isArabic ? 'إجمالي المعتمد: $amount' : 'Confirmed total: $amount';
}
