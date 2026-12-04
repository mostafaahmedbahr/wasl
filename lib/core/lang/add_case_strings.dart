import 'package:wasl/core/lang/app_strings.dart';

/// Bilingual copy for the add-new-case flow.
extension AddCaseStringsX on AppStrings {
  String get addCaseEyebrow => isArabic ? 'سجل الأسر' : 'Household registry';
  String get addCaseTitle => isArabic ? 'إضافة حالة جديدة' : 'Add new case';
  String get addCaseSubtitle => isArabic
      ? 'سجّل بيانات الأسرة وأرفق مستنداتها، ثم راجعها قبل الحفظ.'
      : 'Capture the household and its documents, then review before saving.';
  String get addCaseAutoCode => isArabic ? 'كود تلقائي' : 'Auto code';
  String get addCaseAutoCodeHint => isArabic
      ? 'يُولَّد عند الحفظ بصيغة CASE-00001'
      : 'Generated on save as CASE-00001';
  String get addCaseStatusNew => isArabic ? 'جديد' : 'New';
  String addCaseStepOf(int step, int total) =>
      isArabic ? 'المرحلة $step من $total' : 'Stage $step of $total';

  // Step titles and intros.
  String get addCaseStepBasics => isArabic ? 'البيانات الأساسية' : 'Basics';
  String get addCaseStepAddress => isArabic ? 'العنوان والسكن' : 'Address';
  String get addCaseStepFamily => isArabic ? 'أفراد الأسرة' : 'Family';
  String get addCaseStepAssessment =>
      isArabic ? 'التقييم الاجتماعي' : 'Assessment';
  String get addCaseStepNeeds => isArabic ? 'الاحتياجات والمساعدات' : 'Needs';
  String get addCaseStepDocuments => isArabic ? 'المستندات' : 'Documents';
  String get addCaseStepReview => isArabic ? 'المراجعة النهائية' : 'Review';

  String get addCaseBasicsTitle =>
      isArabic ? 'بيانات الحالة والهوية' : 'Case and identity details';
  String get addCaseBasicsSubtitle => isArabic
      ? 'ابدأ بالاسم الرباعي والرقم القومي؛ سيُستخرج تاريخ الميلاد تلقائياً.'
      : 'Start with the full name and national ID; the birth date is extracted automatically.';
  String get addCaseAddressTitle =>
      isArabic ? 'مكان الإقامة' : 'Place of residence';
  String get addCaseAddressSubtitle => isArabic
      ? 'المحافظة والمدينة وطبيعة السكن تساعد في توجيه المساعدة.'
      : 'Governorate, city and housing type help route the right support.';
  String get addCaseFamilyTitle =>
      isArabic ? 'تكوين الأسرة' : 'Household composition';
  String get addCaseFamilySubtitle => isArabic
      ? 'أدخل الأعداد الأساسية، ويمكنك إضافة بيانات الأفراد تفصيلياً.'
      : 'Enter the key counts; member details are optional.';
  String get addCaseAssessmentTitle => isArabic
      ? 'التقييم الاجتماعي والاقتصادي'
      : 'Social and economic assessment';
  String get addCaseAssessmentSubtitle => isArabic
      ? 'سجّل الدخل والمصروفات والظروف المؤثرة وملاحظات الباحث.'
      : 'Record income, expenses, affecting conditions and researcher notes.';
  String get addCaseNeedsTitle =>
      isArabic ? 'الاحتياجات المطلوبة' : 'Required support';
  String get addCaseNeedsSubtitle => isArabic
      ? 'حدّد نوع كل احتياج وكميته وأولويته، وسجّل المساعدات السابقة.'
      : 'Define each need, its quantity and priority, then record previous aid.';
  String get addCaseDocumentsTitle =>
      isArabic ? 'المستندات المرفقة' : 'Attached documents';
  String get addCaseDocumentsSubtitle => isArabic
      ? 'صورتا البطاقة مطلوبتان، وباقي المستندات اختيارية.'
      : 'Both ID card sides are required; the other documents are optional.';
  String get addCaseOtherDocumentsSection =>
      isArabic ? 'مستندات إضافية' : 'Other documents';
  String get addCaseReviewTitle =>
      isArabic ? 'المراجعة النهائية' : 'Final review';
  String get addCaseReviewSubtitle => isArabic
      ? 'راجع البيانات والمستندات؛ لا تُحفظ الحالة قبل تأكيدك.'
      : 'Review the data and documents; nothing is saved before you confirm.';
  String get addCaseAttached => isArabic ? 'مرفق' : 'Attached';
  String get addCaseNotAttached => isArabic ? 'غير مرفق' : 'Not attached';

  // Actions.
  String get addCaseNext => isArabic ? 'التالي' : 'Next';
  String get addCasePrevious => isArabic ? 'السابق' : 'Back';
  String get addCaseSave => isArabic ? 'حفظ الحالة' : 'Save case';
  String get addCaseSaving =>
      isArabic ? 'جارٍ حفظ الحالة...' : 'Saving case...';
  String get addCaseAddAnother =>
      isArabic ? 'إضافة حالة أخرى' : 'Add another case';
  String get addCaseRetry => isArabic ? 'إعادة المحاولة' : 'Retry';
  String get addCaseRemove => isArabic ? 'حذف' : 'Remove';
  String get addCaseChange => isArabic ? 'تغيير' : 'Change';
  String get addCaseAdd => isArabic ? 'إضافة' : 'Add';
  String get addCaseOptional => isArabic ? 'اختياري' : 'Optional';
  String get addCaseRequired => isArabic ? 'مطلوب' : 'Required';
  String get addCaseNotProvided => isArabic ? 'غير مسجل' : 'Not provided';
  String get addCaseYes => isArabic ? 'نعم' : 'Yes';
  String get addCaseNo => isArabic ? 'لا' : 'No';
  String get addCaseCurrency => isArabic ? 'ج.م' : 'EGP';

  // Basics.
  String get addCaseFullName => isArabic ? 'اسم الحالة رباعي' : 'Full name';
  String get addCaseFullNameHint => isArabic
      ? 'الاسم الأول واسم الأب والجد والعائلة'
      : 'First, father, grandfather and family name';
  String get addCaseNationalId => isArabic ? 'الرقم القومي' : 'National ID';
  String get addCaseNationalIdHint => isArabic
      ? '14 رقماً كما هو في البطاقة'
      : '14 digits as printed on the card';
  String get addCasePrimaryPhone =>
      isArabic ? 'رقم الهاتف الأساسي' : 'Primary phone';
  String get addCasePrimaryPhoneHint => '01xxxxxxxxx';
  String get addCaseAlternatePhone =>
      isArabic ? 'رقم هاتف بديل' : 'Alternate phone';
  String get addCaseDateOfBirth => isArabic ? 'تاريخ الميلاد' : 'Date of birth';
  String get addCaseDateOfBirthExtracted => isArabic
      ? 'تم استخراجه من الرقم القومي — يمكنك تعديله.'
      : 'Extracted from the national ID — you can edit it.';
  String get addCaseMaritalStatus =>
      isArabic ? 'الحالة الاجتماعية' : 'Marital status';
  String get addCaseIdCardSection =>
      isArabic ? 'صورة بطاقة الرقم القومي' : 'National ID images';
  String get addCaseIdFront => isArabic ? 'الوجه الأمامي' : 'Front side';
  String get addCaseIdBack => isArabic ? 'الوجه الخلفي' : 'Back side';
  String get addCaseImageHint => isArabic
      ? 'صورة واضحة، يفضّل إضاءة جيدة'
      : 'A clear photo with good lighting';
  String get addCaseTapToAttach => isArabic ? 'اضغط للإرفاق' : 'Tap to attach';
  String get addCaseRemoveImage => isArabic ? 'إزالة الصورة' : 'Remove image';
  String get addCaseImageRequired =>
      isArabic ? 'هذه الصورة مطلوبة' : 'This image is required';

  // Address.
  String get addCaseGovernorate => isArabic ? 'المحافظة' : 'Governorate';
  String get addCaseCity => isArabic ? 'المدينة / المركز' : 'City / center';
  String get addCaseCityHint => isArabic ? 'اختر المدينة' : 'Select a city';
  String get addCaseAddressDetails =>
      isArabic ? 'العنوان التفصيلي' : 'Detailed address';
  String get addCaseAddressDetailsHint => isArabic
      ? 'الشارع ورقم المبنى وعلامة مميزة (اختياري)'
      : 'Street, building and landmark (optional)';
  String get addCaseHousingType => isArabic ? 'طبيعة السكن' : 'Housing type';
  String get addCaseRentAmount =>
      isArabic ? 'قيمة الإيجار الشهري' : 'Monthly rent';
  String get addCaseRentAmountHint =>
      isArabic ? 'أدخل المبلغ بالجنيه' : 'Enter the amount in EGP';

  // Family.
  String get addCaseFamilySize =>
      isArabic ? 'عدد أفراد الأسرة' : 'Household size';
  String get addCaseWorkingCount =>
      isArabic ? 'عدد الأفراد العاملين' : 'Working members';
  String get addCaseChildrenCount => isArabic ? 'عدد الأطفال' : 'Children';
  String get addCaseElderlyCount =>
      isArabic ? 'عدد كبار السن' : 'Elderly members';
  String get addCaseDisabledCount =>
      isArabic ? 'عدد ذوي الإعاقة' : 'Members with disabilities';
  String get addCaseStudentsCount => isArabic ? 'عدد الطلاب' : 'Students';
  String get addCaseMembersSection =>
      isArabic ? 'بيانات الأفراد (اختياري)' : 'Member details (optional)';
  String get addCaseAddMember => isArabic ? 'إضافة فرد' : 'Add member';
  String get addCaseMemberNumber => isArabic ? 'فرد' : 'Member';
  String get addCaseMemberName => isArabic ? 'الاسم' : 'Name';
  String get addCaseRelation => isArabic ? 'صلة القرابة' : 'Relation';
  String get addCaseAge => isArabic ? 'السن' : 'Age';
  String get addCaseEducation => isArabic ? 'الحالة التعليمية' : 'Education';
  String get addCaseEmployment => isArabic ? 'الحالة الوظيفية' : 'Employment';

  // Assessment.
  String get addCaseClassification =>
      isArabic ? 'تصنيف الحالة' : 'Case classification';
  String get addCaseSocialStatusDetails =>
      isArabic ? 'الحالة الاجتماعية التفصيلية' : 'Detailed social status';
  String get addCaseSocialStatusHint => isArabic
      ? 'وصف مختصر للظروف الاجتماعية'
      : 'A short description of the social situation';
  String get addCaseIncomeSource =>
      isArabic ? 'مصدر دخل الأسرة' : 'Household income source';
  String get addCaseIncomeSourceHint => isArabic
      ? 'مثال: عمل يومي، معاش، مساعدة أقارب'
      : 'For example: daily work, pension, relatives';
  String get addCaseMonthlyIncome =>
      isArabic ? 'متوسط الدخل الشهري' : 'Average monthly income';
  String get addCaseMonthlyExpenses =>
      isArabic ? 'إجمالي المصروفات الشهرية' : 'Total monthly expenses';
  String get addCaseHasDebts => isArabic
      ? 'توجد ديون أو التزامات مالية'
      : 'Debts or financial obligations';
  String get addCaseDebtsAmount =>
      isArabic ? 'قيمة الديون / الالتزامات' : 'Debt / obligation amount';
  String get addCaseHasBreadwinner =>
      isArabic ? 'يوجد عائل للأسرة' : 'Household has a breadwinner';
  String get addCaseHasHealthIssues => isArabic
      ? 'توجد أمراض أو ظروف صحية مؤثرة'
      : 'Health conditions affect the household';
  String get addCaseHealthDetails =>
      isArabic ? 'تفاصيل الحالة الصحية' : 'Health details';
  String get addCaseResearcherNotes =>
      isArabic ? 'ملاحظات الباحث الاجتماعي' : 'Social researcher notes';
  String get addCaseResearcherNotesHint =>
      isArabic ? 'ملاحظات ميدانية أو توصيات' : 'Field notes or recommendations';
  String get addCaseVisitSection =>
      isArabic ? 'زيارة الباحث الميداني (اختياري)' : 'Field visit (optional)';
  String get addCaseVisitDate => isArabic ? 'تاريخ الزيارة' : 'Visit date';
  String get addCaseVisitResult => isArabic ? 'نتيجة الزيارة' : 'Visit result';
  String get addCaseVisitResultHint =>
      isArabic ? 'ملخص نتيجة الزيارة' : 'Summary of the visit outcome';

  // Needs.
  String get addCaseNeedType => isArabic ? 'نوع المساعدة' : 'Support type';
  String get addCaseNeedDescription =>
      isArabic ? 'نوع الاحتياج بالتفصيل' : 'Need details';
  String get addCaseNeedDescriptionHint => isArabic
      ? 'وصف الاحتياج والغرض منه'
      : 'Describe the need and its purpose';
  String get addCaseQuantity =>
      isArabic ? 'الكمية المطلوبة' : 'Required quantity';
  String get addCaseUnit => isArabic ? 'وحدة القياس' : 'Unit';
  String get addCasePriority => isArabic ? 'درجة الأولوية' : 'Priority';
  String get addCaseNeedNumber => isArabic ? 'احتياج' : 'Need';
  String get addCaseAddNeed =>
      isArabic ? 'إضافة احتياج آخر' : 'Add another need';
  String get addCasePreviousAidSection =>
      isArabic ? 'المساعدات السابقة' : 'Previous aid';
  String get addCaseReceivedAidBefore => isArabic
      ? 'هل حصلت الحالة على مساعدات سابقاً؟'
      : 'Has the household received aid before?';
  String get addCaseLastAidDate =>
      isArabic ? 'تاريخ آخر مساعدة' : 'Last aid date';
  String get addCaseLastAidValue =>
      isArabic ? 'قيمة آخر مساعدة' : 'Last aid value';
  String get addCaseLastAidDescription =>
      isArabic ? 'وصف آخر مساعدة' : 'Last aid description';

  // Documents and review.
  String get addCaseDocumentsSection =>
      isArabic ? 'المستندات المرفقة' : 'Attached documents';
  String get addCaseMedicalDocument =>
      isArabic ? 'مستند طبي' : 'Medical document';
  String get addCaseSocialResearch =>
      isArabic ? 'بحث اجتماعي مرفق' : 'Attached social research';
  String get addCaseEmployeeName => isArabic
      ? 'اسم الموظف الذي سجّل الحالة'
      : 'Employee who registered the case';
  String get addCaseRegistrationDate =>
      isArabic ? 'تاريخ تسجيل الحالة' : 'Registration date';
  String get addCaseRegistrationDateHint => isArabic
      ? 'يُسجَّل تلقائياً من الخادم عند الحفظ.'
      : 'Recorded automatically by the server on save.';
  String get addCaseReviewConfirm => isArabic
      ? 'أقر بأن البيانات والمستندات المرفقة صحيحة، وأن الحالة تحتاج مراجعة الجمعية.'
      : 'I confirm the data and documents are correct and require charity review.';
  String get addCaseReviewConfirmError => isArabic
      ? 'يجب تأكيد مراجعة البيانات قبل الحفظ'
      : 'Confirm the review before saving';
  String get addCaseReviewBasics => isArabic ? 'البيانات الأساسية' : 'Basics';
  String get addCaseReviewAddress => isArabic ? 'العنوان والسكن' : 'Address';
  String get addCaseReviewFamily => isArabic ? 'أفراد الأسرة' : 'Family';
  String get addCaseReviewAssessment =>
      isArabic ? 'التقييم الاجتماعي' : 'Assessment';
  String get addCaseReviewNeeds =>
      isArabic ? 'الاحتياجات والمساعدات' : 'Needs and aid';
  String get addCaseReviewDocuments => isArabic ? 'المستندات' : 'Documents';
  String get addCaseReviewRegistration =>
      isArabic ? 'بيانات التسجيل' : 'Registration';
  String get addCaseNoNeeds => isArabic ? 'لم تُضف احتياجات' : 'No needs added';
  String get addCaseNoMembers =>
      isArabic ? 'لم تُضف بيانات أفراد' : 'No member details added';

  // Duplicate detection.
  String get addCaseDuplicateChecking =>
      isArabic ? 'جارٍ التحقق من التكرار...' : 'Checking for duplicates...';
  String get addCaseDuplicateClear => isArabic
      ? 'لا توجد حالات مسجلة بنفس الرقم القومي.'
      : 'No cases use this national ID.';
  String addCaseDuplicateFound(int count) => isArabic
      ? 'تم العثور على $count حالة/حالات مسجلة بنفس الرقم القومي.'
      : 'Found $count existing case(s) with this national ID.';
  String get addCaseDuplicateHint => isArabic
      ? 'راجع الحالات السابقة قبل المتابعة. لا يتم الدمج تلقائياً.'
      : 'Review the existing cases before continuing. Nothing is merged automatically.';
  String get addCaseDuplicateFailed =>
      isArabic ? 'تعذّر التحقق من التكرار.' : 'Could not check for duplicates.';
  String get addCaseDuplicateRetry => isArabic ? 'إعادة التحقق' : 'Check again';

  // Success.
  String get addCaseSuccessTitle =>
      isArabic ? 'تم حفظ الحالة بنجاح' : 'Case saved successfully';
  String addCaseSuccessBody(String code) => isArabic
      ? 'أُنشئت الحالة بالكود $code وهي الآن «جديد» بانتظار المراجعة.'
      : 'Case $code was created and is now “New”, awaiting review.';
  String addCaseSavedToast(String code) =>
      isArabic ? 'تم حفظ الحالة $code بنجاح' : 'Case $code saved successfully';
  String get addCaseSuccessCodeLabel => isArabic ? 'كود الحالة' : 'Case code';
  String get addCaseSuccessStatusLabel =>
      isArabic ? 'حالة الطلب' : 'Case status';

  // Validation and failures.
  String get addCaseFullNameRequired =>
      isArabic ? 'اسم الحالة مطلوب' : 'Case name is required';
  String get addCaseFullNameQuadRequired => isArabic
      ? 'أدخل الاسم رباعياً (4 مقاطع على الأقل)'
      : 'Enter the full four-part name (at least 4 words)';
  String get addCaseNationalIdRequired =>
      isArabic ? 'الرقم القومي مطلوب' : 'National ID is required';
  String get addCaseNationalIdInvalid => isArabic
      ? 'أدخل رقماً قومياً مصرياً صحيحاً (14 رقماً)'
      : 'Enter a valid Egyptian national ID (14 digits)';
  String get addCasePrimaryPhoneRequired =>
      isArabic ? 'رقم الهاتف الأساسي مطلوب' : 'Primary phone is required';
  String get addCasePhoneInvalid => isArabic
      ? 'أدخل رقم هاتف مصري صحيح (11 رقماً)'
      : 'Enter a valid Egyptian phone number (11 digits)';
  String get addCaseAlternatePhoneInvalid => isArabic
      ? 'رقم الهاتف البديل غير صحيح'
      : 'Alternate phone number is invalid';
  String get addCaseDateOfBirthRequired =>
      isArabic ? 'تاريخ الميلاد مطلوب' : 'Date of birth is required';
  String get addCaseMaritalRequired =>
      isArabic ? 'اختر الحالة الاجتماعية' : 'Select a marital status';
  String get addCaseGovernorateRequired =>
      isArabic ? 'اختر المحافظة' : 'Select a governorate';
  String get addCaseCityRequired => isArabic ? 'اختر المدينة' : 'Select a city';
  String get addCaseHousingRequired =>
      isArabic ? 'اختر طبيعة السكن' : 'Select a housing type';
  String get addCaseRentRequired => isArabic
      ? 'قيمة الإيجار مطلوبة عند اختيار «إيجار»'
      : 'Rent is required for rented housing';
  String get addCaseAmountInvalid =>
      isArabic ? 'أدخل مبلغاً صحيحاً' : 'Enter a valid amount';
  String get addCaseCountRequired => isArabic ? 'أدخل العدد' : 'Enter a count';
  String get addCaseCountInvalid =>
      isArabic ? 'أدخل عدداً صحيحاً' : 'Enter a valid count';
  String get addCaseFamilySizeMin => isArabic
      ? 'عدد أفراد الأسرة يجب أن يكون 1 على الأقل'
      : 'Household size must be at least 1';
  String get addCaseCountExceedsFamily => isArabic
      ? 'لا يمكن أن يتجاوز العدد إجمالي أفراد الأسرة'
      : 'Count cannot exceed the household size';
  String get addCaseMemberNameRequired =>
      isArabic ? 'اسم الفرد مطلوب' : 'Member name is required';
  String get addCaseRelationRequired =>
      isArabic ? 'اختر صلة القرابة' : 'Select a relation';
  String get addCaseAgeRequired => isArabic ? 'السن مطلوب' : 'Age is required';
  String get addCaseAgeInvalid =>
      isArabic ? 'أدخل سناً بين 0 و120' : 'Enter an age between 0 and 120';
  String get addCaseClassificationRequired =>
      isArabic ? 'اختر تصنيف الحالة' : 'Select a classification';
  String get addCaseSocialStatusRequired => isArabic
      ? 'اكتب وصفاً للحالة الاجتماعية'
      : 'Describe the social situation';
  String get addCaseIncomeSourceRequired =>
      isArabic ? 'مصدر الدخل مطلوب' : 'Income source is required';
  String get addCaseIncomeRequired =>
      isArabic ? 'أدخل الدخل الشهري' : 'Enter monthly income';
  String get addCaseExpensesRequired =>
      isArabic ? 'أدخل المصروفات الشهرية' : 'Enter monthly expenses';
  String get addCaseHealthDetailsRequired =>
      isArabic ? 'اكتب تفاصيل الحالة الصحية' : 'Enter the health details';
  String get addCaseNeedTypeRequired =>
      isArabic ? 'اختر نوع المساعدة' : 'Select a support type';
  String get addCaseNeedDescriptionRequired =>
      isArabic ? 'اكتب تفاصيل الاحتياج' : 'Describe the need';
  String get addCaseQuantityRequired =>
      isArabic ? 'أدخل الكمية المطلوبة' : 'Enter the required quantity';
  String get addCaseQuantityInvalid =>
      isArabic ? 'أدخل كمية صحيحة أكبر من صفر' : 'Enter a quantity above zero';
  String get addCaseUnitRequired =>
      isArabic ? 'اختر وحدة القياس' : 'Select a unit';
  String get addCasePriorityRequired =>
      isArabic ? 'اختر درجة الأولوية' : 'Select a priority';
  String get addCaseEmployeeRequired =>
      isArabic ? 'اسم الموظف مطلوب' : 'Employee name is required';
  String get addCaseImageUploadFailed => isArabic
      ? 'تعذّر رفع إحدى الصور. تحقق من الإعدادات وحاول مجدداً.'
      : 'An image could not be uploaded. Check the setup and try again.';
  String get addCaseImagePickFailed => isArabic
      ? 'تعذّر اختيار الصورة. حاول مرة أخرى.'
      : 'Could not pick the image. Try again.';
  String get addCaseSaveFailed => isArabic
      ? 'تعذّر حفظ الحالة. حاول مرة أخرى.'
      : 'Could not save the case. Try again.';
  String get addCaseLookupFailed => isArabic
      ? 'تعذّر التحقق من التكرار. حاول مرة أخرى.'
      : 'Could not check duplicates. Try again.';
  String get addCaseNotSignedIn =>
      isArabic ? 'يجب تسجيل الدخول لحفظ الحالة.' : 'Sign in to save the case.';
  String get addCasePermissionDenied => isArabic
      ? 'لا تملك صلاحية حفظ الحالة.'
      : 'You do not have permission to save cases.';
  String get addCaseFirebaseUnavailable => isArabic
      ? 'خدمة الحفظ غير مهيأة على هذا الجهاز.'
      : 'Case storage is not configured on this device.';
  String get addCaseCloudinaryNotConfigured => isArabic
      ? 'رفع الصور غير مهيأ على هذا الجهاز.'
      : 'Image upload is not configured on this device.';

  /// Localized failure text for a case repository error code.
  String get addCaseIdHashNotConfigured => isArabic
      ? 'حماية الرقم القومي غير مُعدّة في هذا الإصدار (WASL_ID_PEPPER).'
      : 'National ID protection is not configured in this build (WASL_ID_PEPPER).';
  String get addCaseNotOrgMember => isArabic
      ? 'حسابك غير مرتبط بدور داخل جمعية، لذلك لا يمكنه تسجيل حالات.'
      : 'Your account has no organization role, so it cannot register cases.';

  String addCaseError(String? code) => switch (code) {
    'case_lookup_failed' => addCaseLookupFailed,
    'case_write_failed' => addCaseSaveFailed,
    'not_signed_in' => addCaseNotSignedIn,
    'permission_denied' => addCasePermissionDenied,
    'firebase_unavailable' => addCaseFirebaseUnavailable,
    'cloudinary_not_configured' => addCaseCloudinaryNotConfigured,
    'cloudinary_upload_failed' => addCaseImageUploadFailed,
    'id_pepper_not_configured' => addCaseIdHashNotConfigured,
    'not_org_member' => addCaseNotOrgMember,
    'account_suspended' =>
      isArabic
          ? 'حسابك موقوف من إدارة التطبيق، لذلك لا يمكنه حفظ حالات.'
          : 'Your account is suspended by the app admin, so it cannot save cases.',
    'charity_inactive' =>
      isArabic
          ? 'الجمعية غير مفعّلة (isActive = false)، لذلك لا يمكنها حفظ حالات.'
          : 'This charity is not active (isActive = false), so it cannot save cases.',
    'charity_rejected' =>
      isArabic
          ? 'تم رفض الجمعية من إدارة التطبيق، لذلك لا يمكنها حفظ حالات. يمكن لمدير التطبيق اعتمادها من شاشة الجمعيات.'
          : 'The app admin rejected this charity, so it cannot save cases. The admin can approve it from the Charities screen.',
    _ => addCaseSaveFailed,
  };
}
