/// Feature copy for the donor and organization surfaces.
class UiStrings {
  const UiStrings(this.isArabic);

  final bool isArabic;

  String _t(String ar, String en) => isArabic ? ar : en;

  // Navigation
  String get navHome => _t('الرئيسية', 'Home');
  String get navCases => _t('الحالات', 'Cases');
  String get navDonations => _t('تبرعاتي', 'My donations');
  String get navReports => _t('التقارير', 'Reports');
  String get navMore => _t('المزيد', 'More');
  String get navAddCase => _t('إضافة حالة', 'Add case');
  String get donorSpaceLabel => _t('مساحة المتبرع', 'Donor space');
  String get orgSpaceLabel => _t('مساحة الجمعية', 'Organization space');

  // Page titles
  String get donorHomeTitle => _t('الرئيسية - متبرع', 'Donor home');
  String get donorCasesTitle => _t('الحالات', 'Cases');
  String get donorDonationsTitle => _t('تبرعاتي', 'My donations');
  String get donorMoreTitle => _t('المزيد', 'More');
  String get orgHomeTitle => _t('الرئيسية - جمعية', 'Organization home');
  String get orgCasesTitle => _t('الحالات', 'Cases');
  String get orgReportsTitle => _t('التقارير', 'Reports');
  String get orgMoreTitle => _t('المزيد', 'More');
  String get orgAddCaseTitle => _t('إضافة حالة جديدة', 'Add new case');

  // Add case flow (multi-step).
  String get caseStepOwner => _t('1. معلومات صاحب الحالة', '1. Case owner');
  String get caseStepFamily => _t('2. بيانات الأسرة', '2. Family data');
  String get caseStepCase => _t('3. بيانات الحالة', '3. Case data');
  String get caseStepNeeds => _t('4. الاحتياجات', '4. Needs');
  String get caseStepDocs => _t('5. المستندات', '5. Documents');

  String get caseOwnerName => _t('اسم صاحب الحالة', 'Case owner name');
  String get caseNationalId => _t('الرقم القومي', 'National ID');
  String get casePhone => _t('رقم الهاتف', 'Phone number');
  String get caseGender => _t('النوع', 'Gender');
  String get caseDateOfBirth => _t('تاريخ الميلاد', 'Date of birth');
  String get caseMaritalStatus => _t('الحالة الاجتماعية', 'Marital status');
  String get caseMarried => _t('متزوج', 'Married');
  String get caseSingle => _t('أعزب', 'Single');
  String get caseWidowed => _t('أرمل', 'Widowed');
  String get caseDivorced => _t('مطلق', 'Divorced');

  String get caseFamilySize => _t('عدد أفراد الأسرة', 'Family size');
  String get caseChildrenCount => _t('عدد الأطفال', 'Number of children');
  String get caseWorkingMembers => _t('عدد الأفراد العاملين', 'Working members');
  String get caseMonthlyIncome => _t('إجمالي الدخل الشهري', 'Monthly income');
  String get caseIncomeSource => _t('مصدر الدخل', 'Income source');
  String get caseResidence => _t('محل الإقامة', 'Residence');
  String get caseGovernorate => _t('المحافظة', 'Governorate');
  String get caseCity => _t('المدينة', 'City');
  String get caseAddress => _t('العنوان', 'Address');

  String get caseType => _t('نوع الحالة', 'Case type');
  String get caseTitle => _t('عنوان الحالة', 'Case title');
  String get caseDescription => _t('وصف الحالة والظروف', 'Case description');
  String get caseNeedLevel => _t('درجة الاحتياج', 'Need level');
  String get caseNeedUrgent => _t('عاجلة', 'Urgent');
  String get caseNeedMedium => _t('متوسطة', 'Medium');
  String get caseNeedNormal => _t('عادية', 'Normal');

  String get caseAidType => _t('نوع المساعدة المطلوبة', 'Aid type required');
  String get caseNeedDescription => _t('وصف الاحتياج', 'Need description');
  String get caseRequiredQuantity => _t('الكمية المطلوبة', 'Required quantity');
  String get caseEstimatedCost => _t('التكلفة التقديرية', 'Estimated cost');
  String get caseAdditionalNotes => _t('ملاحظات إضافية', 'Additional notes');

  String get caseNationalIdImage => _t('صورة بطاقة الرقم القومي', 'National ID image');
  String get caseAdditionalDocs => _t('مستندات إضافية', 'Additional documents');
  String get caseMaxFiles => _t('حد أقصى ٣ ملفات أو ٣ صور', 'Max 3 files or 3 images');
  String get casePickImage => _t('اختيار صورة', 'Pick image');
  String get casePickDocs => _t('اختيار مستندات', 'Pick documents');
  String get caseRemove => _t('إزالة', 'Remove');
  String get caseNext => _t('التالي', 'Next');
  String get caseBack => _t('السابق', 'Back');
  String get caseSubmit => _t('حفظ الحالة', 'Save case');
  String get caseSuccess => _t('تم حفظ الحالة بنجاح', 'Case saved successfully');

  String get caseRequiredField => _t('هذا الحقل مطلوب', 'This field is required');
  String get caseInvalidNumber => _t('أدخل رقماً صحيحاً', 'Enter a valid number');
  String get caseInvalidNationalId => _t('أدخل رقماً قومياً صحيحاً (14 رقماً)', 'Enter a valid national ID (14 digits)');
  String get caseInvalidPhone => _t('أدخل رقم هاتف صحيح', 'Enter a valid phone number');
  String get caseRequiredImage => _t('صورة بطاقة الرقم القومي مطلوبة', 'National ID image is required');
  String get caseMaxFilesError => _t('لا يمكن اختيار أكثر من ٣ ملفات', 'Cannot select more than 3 files');

  // Case details
  String get caseDetailsTitle => _t('تفاصيل الحالة', 'Case details');
  String get caseLocation => _t('الموقع', 'Location');
  String get caseStory => _t('قصة الحالة', 'Case story');
  String get caseProgress => _t('التقدم', 'Progress');
  String get caseRequired => _t('المطلوب', 'Required');
  String get caseCollected => _t('المُجمَّع', 'Collected');
  String get caseRemaining => _t('المتبقي', 'Remaining');
  String get caseAcceptingDonations => _t('يقبل التبرعات', 'Accepting donations');
  String get caseClosedForDonations => _t('مغلق للتبرعات', 'Closed for donations');
  String get caseDonateNow => _t('تبرع الآن', 'Donate now');
  String get caseNoStory => _t('لا يوجد وصف متاح', 'No description available');
  String get casePublishedAt => _t('تاريخ النشر', 'Published');
}