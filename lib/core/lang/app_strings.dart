import 'package:flutter/material.dart';

/// Bilingual copy for the core shell and login feature.
/// Feature copy moves to ARB files as each feature grows.
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  bool get isArabic => locale.languageCode == 'ar';

  String get appName => isArabic ? 'وصل' : 'WASL';
  String get tagline =>
      isArabic ? 'معاً... نصل للخير' : 'Together we reach good';
  String get coreReady => isArabic ? 'الأساس جاهز' : 'Foundation ready';
  String get coreHint => isArabic
      ? 'تم تهيئة التطبيق واللغة والثيم. الميزات تُضاف تدريجياً.'
      : 'App, language and theme are configured. Features are added slice by slice.';
  String get switchLanguage => isArabic ? 'English' : 'العربية';
  String get switchTheme => isArabic ? 'تغيير المظهر' : 'Toggle theme';
  String get firebaseReady => isArabic ? 'Firebase جاهز' : 'Firebase ready';

  String get authWelcome => isArabic ? 'مرحباً بعودتك' : 'Welcome back';
  String get authSubtitle => isArabic
      ? 'دخول آمن إلى سجل وصل الموثوق.'
      : 'Secure access to the trusted WASL registry.';
  String get authTrusted =>
      isArabic ? 'وصول آمن وموثوق' : 'Secure, trusted access';
  String get authPrivacyNote => isArabic
      ? 'خصوصية أسرنا أولويتنا.'
      : 'Protecting families is our priority.';
  String get resetCheckInbox => isArabic ? 'تحقق من بريدك' : 'Check your inbox';

  String get demoReady => isArabic ? 'وضع العرض جاهز' : 'Demo mode ready';
  String get loginTitle => isArabic ? 'تسجيل الدخول' : 'Sign in';
  String get loginHint => isArabic
      ? 'أدخل بيانات حسابك للمتابعة إلى منصة وصل.'
      : 'Enter your account details to continue to WASL.';
  String get email => isArabic ? 'البريد الإلكتروني' : 'Email';
  String get requiredEmail =>
      isArabic ? 'البريد الإلكتروني مطلوب' : 'Email is required';
  String get password => isArabic ? 'كلمة المرور' : 'Password';
  String get signIn => isArabic ? 'دخول' : 'Sign in';
  String get signOut => isArabic ? 'خروج' : 'Sign out';
  String get signedOut => isArabic ? 'تم تسجيل الخروج' : 'Signed out';
  String get showPassword => isArabic ? 'إظهار كلمة المرور' : 'Show password';
  String get hidePassword => isArabic ? 'إخفاء كلمة المرور' : 'Hide password';
  String get welcome => isArabic ? 'مرحباً' : 'Welcome';
  String get signedInAs => isArabic ? 'مسجّل الدخول كـ' : 'Signed in as';
  String get loginSuccess =>
      isArabic ? 'تم تسجيل الدخول بنجاح' : 'Signed in successfully';
  String get passwordResetSent =>
      isArabic ? 'تم إرسال رابط إعادة التعيين' : 'Password reset link sent';

  String get invalidEmail => isArabic
      ? 'أدخل بريداً إلكترونياً صحيحاً'
      : 'Enter a valid email address';
  String get requiredPassword =>
      isArabic ? 'كلمة المرور مطلوبة' : 'Password is required';
  String get emptyFields => isArabic
      ? 'أكمل البريد الإلكتروني وكلمة المرور'
      : 'Complete email and password';

  String get splashLoading =>
      isArabic ? 'جارٍ تجهيز وصل...' : 'Preparing WASL...';
  String get splashReplay => isArabic ? 'إعادة تشغيل السبلاش' : 'Replay splash';
  String get splashPreviewHint => isArabic
      ? 'اكتمل العرض — هنا تظهر الشاشة التالية.'
      : 'Intro finished — this is where the next screen goes.';
  String get createAccount => isArabic ? 'إنشاء حساب' : 'Create account';
  String get registerTitle => isArabic ? 'حساب جديد' : 'New account';
  String get registerHint => isArabic
      ? 'أنشئ حسابك للمتابعة إلى منصة وصل.'
      : 'Create your account to continue to WASL.';
  String get registerNote => isArabic
      ? 'في وضع Firebase تُنسب الأدوار من قِبل مدير المنصة بعد إنشاء الحساب.'
      : 'In Firebase mode, roles are assigned by the platform admin after sign-up.';
  String get displayName => isArabic ? 'الاسم الكامل' : 'Full name';
  String get requiredName => isArabic ? 'الاسم مطلوب' : 'Name is required';
  String get confirmPassword =>
      isArabic ? 'تأكيد كلمة المرور' : 'Confirm password';
  String get passwordMismatch =>
      isArabic ? 'كلمتا المرور غير متطابقتين' : 'Passwords do not match';
  String get weakPassword => isArabic
      ? 'كلمة المرور ضعيفة (6 أحرف على الأقل)'
      : 'Weak password (at least 6 characters)';
  String get emailAlreadyUsed =>
      isArabic ? 'البريد مستخدم بالفعل' : 'Email already in use';
  String get userNotFound =>
      isArabic ? 'لا يوجد حساب بهذا البريد' : 'No account found for this email';
  String get tooManyRequests =>
      isArabic ? 'محاولات كثيرة، حاول لاحقاً' : 'Too many attempts, try later';
  String get networkError => isArabic
      ? 'تعذّر الاتصال، تحقق من الإنترنت'
      : 'Connection failed, check your internet';
  String get operationNotAllowed =>
      isArabic ? 'هذه العملية غير مفعّلة' : 'This operation is not enabled';
  String get forgotPassword =>
      isArabic ? 'نسيت كلمة المرور؟' : 'Forgot password?';
  String get resetTitle =>
      isArabic ? 'إعادة تعيين كلمة المرور' : 'Reset password';
  String get resetHint => isArabic
      ? 'أدخل بريدك وسنرسل لك رابط إعادة التعيين.'
      : 'Enter your email and we will send a reset link.';
  String get sendResetLink => isArabic ? 'إرسال الرابط' : 'Send reset link';
  String get resetLinkSent => isArabic
      ? 'لو البريد مسجل في wasl، هيوصلك رابط إعادة تعيين كلمة المرور.'
      : 'If the email is registered with wasl, a password reset link will be sent.';
  String get backToSignIn =>
      isArabic ? 'العودة لتسجيل الدخول' : 'Back to sign in';
  String get back => isArabic ? 'رجوع' : 'Back';
  String get haveAccount =>
      isArabic ? 'لديك حساب بالفعل؟' : 'Already have an account?';

  // Registration (REG-1..REG-8).
  String get accountTypeTitle => isArabic ? 'نوع الحساب' : 'Account type';
  String get accountTypeHint => isArabic
      ? 'اختر كيف تريد استخدام وصل؛ لكل نوع بياناته وواجهته.'
      : 'Choose how you will use WASL; each type has its own fields.';
  String get accountTypeDonor => isArabic ? 'متبرع' : 'Donor';
  String get accountTypeDonorHint => isArabic
      ? 'تصفّح الحالات وتابع تبرعاتك.'
      : 'Browse cases and track your donations.';
  String get accountTypeCharity => isArabic ? 'جمعية' : 'Charity';
  String get accountTypeCharityHint => isArabic
      ? 'اعتماد المنصة مطلوب قبل العمل على السجل.'
      : 'Platform approval is required before registry access.';
  String get continueLabel => isArabic ? 'متابعة' : 'Continue';
  String get changeAccountType =>
      isArabic ? 'تغيير نوع الحساب' : 'Change account type';
  String get governorate => isArabic ? 'المحافظة' : 'Governorate';
  String get area => isArabic ? 'المدينة / المنطقة' : 'City / Area';
  String get phone => isArabic ? 'رقم الهاتف' : 'Phone number';
  String get organizationNameAr =>
      isArabic ? 'اسم الجمعية (بالعربية)' : 'Organization name (Arabic)';
  String get organizationNameEn => isArabic
      ? 'اسم الجمعية بالإنجليزية (اختياري)'
      : 'Organization name in English (optional)';
  String get organizationContactEmail => isArabic
      ? 'بريد تواصل الجمعية (اختياري)'
      : 'Organization contact email (optional)';
  String get donorInterests =>
      isArabic ? 'اهتمامات التبرّع (اختياري)' : 'Donation interests (optional)';
  String get showNameInDonations =>
      isArabic ? 'إظهار اسمي في التبرعات' : 'Show my name on donations';
  String get showNameInDonationsHint => isArabic
      ? 'عند الإخفاء يظهر اسم «متبرع».'
      : 'When hidden, donations display “Donor”.';
  String get termsAccepted => isArabic
      ? 'أوافق على الشروط وسياسة الخصوصية'
      : 'I accept the terms and privacy policy';
  String get requiredPhone =>
      isArabic ? 'رقم الهاتف مطلوب' : 'Phone number is required';
  String get invalidPhone => isArabic
      ? 'أدخل رقم هاتف مصري صحيح (11 رقماً)'
      : 'Enter a valid Egyptian phone number (11 digits)';
  String get requiredGovernorate =>
      isArabic ? 'المحافظة مطلوبة' : 'Governorate is required';
  String get requiredArea => isArabic ? 'المدينة مطلوبة' : 'City is required';
  String get requiredTerms => isArabic
      ? 'يجب الموافقة على الشروط والخصوصية'
      : 'You must accept the terms and privacy policy';
  String get requiredOrgName =>
      isArabic ? 'اسم الجمعية مطلوب' : 'Organization name is required';
  String get accountTypeRequired =>
      isArabic ? 'اختر نوع الحساب أولاً' : 'Choose an account type first';
  String get registrationSuccess =>
      isArabic ? 'تم إنشاء حسابك' : 'Your account has been created';

  // Donor specifics.
  String get dateOfBirth => isArabic ? 'تاريخ الميلاد' : 'Date of birth';
  String get gender => isArabic ? 'النوع' : 'Gender';
  String get male => isArabic ? 'ذكر' : 'Male';
  String get female => isArabic ? 'أنثى' : 'Female';
  String get requiredDateOfBirth =>
      isArabic ? 'تاريخ الميلاد مطلوب' : 'Date of birth is required';
  String get invalidDateOfBirth =>
      isArabic ? 'تاريخ الميلاد غير صالح' : 'Invalid date of birth';
  String get requiredGender => isArabic ? 'اختر النوع' : 'Select a gender';

  // Charity step 2.
  String get charityDetailsTitle =>
      isArabic ? 'بيانات الجمعية' : 'Organization details';
  String get charityDetailsHint => isArabic
      ? 'بيانات إضافية تظهر للمتبرعين بعد اعتماد الجمعية.'
      : 'Additional details shown to donors after approval.';
  String get optional => isArabic ? 'اختياري' : 'optional';
  String get publicationNumber =>
      isArabic ? 'رقم إشهار الجمعية' : 'Publication number';
  String get organizationImage =>
      isArabic ? 'صورة الجمعية' : 'Organization image';
  String get uploadOrganizationImage => isArabic ? 'رفع صورة' : 'Upload image';
  String get changeOrganizationImage =>
      isArabic ? 'تغيير الصورة' : 'Change image';
  String get imageUploadedHint =>
      isArabic ? 'تم رفع الصورة بنجاح' : 'Image uploaded successfully';
  String get requiredOrganizationImage =>
      isArabic ? 'صورة الجمعية مطلوبة' : 'Organization image is required';
  String get detailedAddress =>
      isArabic ? 'العنوان بالتفصيل' : 'Detailed address';
  String get detailedAddressHint => isArabic
      ? 'أو اضغط »استخدم موقعي« لتعبئة الإحداثيات.'
      : 'Or tap “Use my location” to fill in coordinates.';
  String get useCurrentLocation =>
      isArabic ? 'استخدم موقعي الحالي' : 'Use my current location';
  String get locationFilled =>
      isArabic ? 'تم تحديد موقعك' : 'Location detected';
  String get locationDenied =>
      isArabic ? 'تم رفض إذن الموقع' : 'Location permission denied';
  String get locationUnavailable =>
      isArabic ? 'تعذّر تحديد الموقع' : 'Location unavailable';
  String get requiredAddressOrLocation => isArabic
      ? 'اكتب العنوان أو استخدم موقعك'
      : 'Enter an address or use your location';
  String get websiteOrFacebook => isArabic
      ? 'الموقع الإلكتروني أو صفحة فيسبوك'
      : 'Website or Facebook page';
  String get invalidUrl =>
      isArabic ? 'أدخل رابطاً صحيحاً' : 'Enter a valid URL';
  String get bankAccountNumber =>
      isArabic ? 'رقم الحساب البنكي' : 'Bank account number';
  String get bankName => isArabic ? 'اسم البنك' : 'Bank name';
  String get bankDataHint => isArabic
      ? 'يُعرض للمتبرعين بعد مراجعة الجمعية والإدارة.'
      : 'Shown to donors after charity and admin review.';
  String get invalidBankAccount =>
      isArabic ? 'رقم الحساب غير صالح' : 'Invalid bank account number';
  String get donationDetailsTitle =>
      isArabic ? 'بيانات التبرّع' : 'Donation details';
  String get donationDetailsHint => isArabic
      ? 'كل الحقول هنا اختيارية، ويمكن إضافتها لاحقاً.'
      : 'All fields here are optional and can be added later.';
  String get backToCharityDetails =>
      isArabic ? 'العودة لبيانات الجمعية' : 'Back to organization details';
  String get backToDetails =>
      isArabic ? 'العودة للبيانات الأساسية' : 'Back to basic details';
  String get cloudinaryNotConfigured => isArabic
      ? 'رفع الصور غير مهيأ بعد'
      : 'Image upload is not configured yet';
  String get cloudinaryUploadFailed => isArabic
      ? 'تعذّر رفع الصورة، حاول مرة أخرى'
      : 'Image upload failed, try again';

  String get onboardingSkip => isArabic ? 'تخطي' : 'Skip';
  String get onboardingNext => isArabic ? 'التالي' : 'Next';
  String get onboardingGetStarted => isArabic ? 'ابدأ الآن' : 'Get started';
  String get onboardingTitle1 =>
      isArabic ? 'منصة واحدة تجمع الخير' : 'One platform for giving';
  String get onboardingBody1 => isArabic
      ? 'وصل تربط الجمعيات والمتبرعين والباحثين الميدانيين حول سجل موحّد للأسر.'
      : 'WASL connects charities, donors and field researchers around one trusted household registry.';
  String get onboardingTitle2 =>
      isArabic ? 'خصوصية تحمي الأسر' : 'Privacy that protects families';
  String get onboardingBody2 => isArabic
      ? 'التطابق يتم بصمة مشفّرة، ولا يُحفظ الرقم القومي كاملاً في الجهاز أو التطبيق.'
      : 'Matching uses a secure HMAC; full national IDs are never stored on the device or in the app.';
  String get onboardingTitle3 =>
      isArabic ? 'أثر واضح بثقة' : 'Clear impact, trusted';
  String get onboardingBody3 => isArabic
      ? 'تبرعاتك مرتبطة بإيصالات، ولا تتحرك العدّادات إلا بعد تأكيد الجمعية.'
      : 'Donations are receipt-based, and counters move only after the charity confirms.';

  String authError(String code) => switch (code) {
    'invalid_credentials' =>
      isArabic ? 'بيانات الدخول غير صحيحة' : 'Invalid email or password',
    'invalid-credential' =>
      isArabic ? 'بيانات الدخول غير صحيحة' : 'Invalid email or password',
    'wrong-password' =>
      isArabic ? 'بيانات الدخول غير صحيحة' : 'Invalid email or password',
    'user-disabled' =>
      isArabic ? 'تم تعطيل هذا الحساب' : 'This account has been disabled',
    'invalid-email' => invalidEmail,
    'empty_fields' => emptyFields,
    'password_mismatch' => passwordMismatch,
    'weak-password' => weakPassword,
    'email-already-in-use' => emailAlreadyUsed,
    'user-not-found' => userNotFound,
    'too-many-requests' => tooManyRequests,
    'network-request-failed' => networkError,
    'operation-not-allowed' => operationNotAllowed,
    _ =>
      isArabic
          ? 'تعذّر إكمال العملية. حاول مرة أخرى.'
          : 'Unable to complete. Please try again.',
  };

  String loginError(String code) => authError(code);

  String registerError(String code) => switch (code) {
    'account_type_required' => accountTypeRequired,
    'required_phone' => requiredPhone,
    'invalid_phone' => invalidPhone,
    'required_governorate' => requiredGovernorate,
    'required_area' => requiredArea,
    'terms_required' => requiredTerms,
    'required_org_name' => requiredOrgName,
    'required_date_of_birth' => requiredDateOfBirth,
    'invalid_date_of_birth' => invalidDateOfBirth,
    'required_gender' => requiredGender,
    'required_organization_image' => requiredOrganizationImage,
    'required_address_or_location' => requiredAddressOrLocation,
    'invalid_url' => invalidUrl,
    'invalid_bank_account' => invalidBankAccount,
    'cloudinary_not_configured' => cloudinaryNotConfigured,
    'cloudinary_upload_failed' => cloudinaryUploadFailed,
    'profile_write_failed' =>
      isArabic
          ? 'تعذّر حفظ الملف الشخصي. حاول مرة أخرى.'
          : 'Could not save the profile. Please try again.',
    _ => authError(code),
  };

  String get organizationsTitle => isArabic ? 'الجمعيات' : 'Organizations';
  String get staffTitle => isArabic ? 'الفريق' : 'Team';
  String get approve => isArabic ? 'اعتماد' : 'Approve';
  String get suspend => isArabic ? 'تعليق' : 'Suspend';
  String get assign => isArabic ? 'تعيين' : 'Assign';
  String get uidLabel => isArabic ? 'معرف المستخدم' : 'User UID';
  String get approved => isArabic ? 'معتمدة' : 'Approved';
  String get pending => isArabic ? 'قيد الاعتماد' : 'Pending';
  String get suspended => isArabic ? 'معلّقة' : 'Suspended';
  String get emptyOrganizations =>
      isArabic ? 'لا توجد جمعيات لعرضها' : 'No organizations to show';
  String get emptyTeam =>
      isArabic ? 'لا يوجد أعضاء في الفريق' : 'No team members';
  String get orgApproved =>
      isArabic ? 'تم اعتماد الجمعية' : 'Organization approved';
  String get orgSuspended =>
      isArabic ? 'تم تعليق الجمعية' : 'Organization suspended';
  String get membershipChanged =>
      isArabic ? 'تم تحديث العضوية' : 'Membership updated';
  String get noPermission => isArabic ? 'لا توجد صلاحية' : 'No permission';
  String get backendError =>
      isArabic ? 'تعذّر إكمال العملية' : 'Operation failed';
  String get openOrganizations =>
      isArabic ? 'إدارة الجمعيات والفريق' : 'Organizations and team';

  String roleLabel(String backendValue) => switch (backendValue) {
    'SUPER_ADMIN' => isArabic ? 'مدير المنصة' : 'Platform admin',
    'ORG_ADMIN' => isArabic ? 'مدير جمعية' : 'Organization admin',
    'ORG_STAFF' => isArabic ? 'موظف جمعية' : 'Organization staff',
    'FIELD_RESEARCHER' => isArabic ? 'باحث ميداني' : 'Field researcher',
    'DONOR' => isArabic ? 'متبرع' : 'Donor',
    _ => isArabic ? 'بدون دور' : 'No role',
  };
}
