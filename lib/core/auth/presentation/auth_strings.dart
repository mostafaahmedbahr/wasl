import 'package:wasl/core/lang/app_strings.dart';

/// Bilingual copy for sign-in, sign-up and password reset.
///
/// Kept inside the feature until the project moves to generated ARB files.
extension AuthStringsX on AppStrings {
  // Shared actions and fields.
  String get authSwitchLanguage => isArabic ? 'English' : 'العربية';
  String get authShowPassword =>
      isArabic ? 'إظهار كلمة المرور' : 'Show password';
  String get authHidePassword =>
      isArabic ? 'إخفاء كلمة المرور' : 'Hide password';
  String get authEmail => isArabic ? 'البريد الإلكتروني' : 'Email';
  String get authEmailHint => 'name@example.com';
  String get authPassword => isArabic ? 'كلمة المرور' : 'Password';
  String get authPasswordHint =>
      isArabic ? '6 أحرف على الأقل' : 'At least 6 characters';
  String get authConfirmPassword =>
      isArabic ? 'تأكيد كلمة المرور' : 'Confirm password';
  String get authFullName => isArabic ? 'الاسم الكامل' : 'Full name';
  String get authFullNameHint =>
      isArabic ? 'الاسم كما يظهر في الهوية' : 'Name as shown on your ID';
  String get authPhone => isArabic ? 'رقم الهاتف' : 'Phone number';
  String get authPhoneHint => '01xxxxxxxxx';
  String get authGovernorate => isArabic ? 'المحافظة' : 'Governorate';
  String get authCity => isArabic ? 'المدينة / المنطقة' : 'City / area';
  String get authCityHint => isArabic ? 'اختر المدينة' : 'Select a city';
  String get authOptional => isArabic ? 'اختياري' : 'Optional';
  String get authContinue => isArabic ? 'متابعة' : 'Continue';
  String get authChange => isArabic ? 'تغيير' : 'Change';

  // Login.
  String get authLoginTitle => isArabic ? 'تسجيل الدخول' : 'Sign in';
  String get authLoginSubtitle => isArabic
      ? 'أدخل بيانات حسابك للمتابعة إلى منصة وصل.'
      : 'Enter your account details to continue to WASL.';
  String get authSignIn => isArabic ? 'دخول' : 'Sign in';
  String get authForgotPassword =>
      isArabic ? 'نسيت كلمة المرور؟' : 'Forgot password?';
  String get authNoAccount => isArabic ? 'ليس لديك حساب؟' : 'New to WASL?';
  String get authCreateAccount => isArabic ? 'إنشاء حساب' : 'Create account';
  String get authLoginSuccess =>
      isArabic ? 'تم التسجيل بنجاح' : 'Signed in successfully';

  // Registration.
  String get authRegisterTitle =>
      isArabic ? 'حساب جديد' : 'Create your account';
  String get authRegisterSubtitle => isArabic
      ? 'انضم إلى وصل وتابع الأثر بثقة.'
      : 'Join WASL and follow impact with confidence.';
  String get authRegisterSuccess =>
      isArabic ? 'تم إنشاء الحساب بنجاح' : 'Account created successfully';
  String get authChooseTypeTitle =>
      isArabic ? 'كيف ستستخدم وصل؟' : 'How will you use WASL?';
  String get authChooseTypeSubtitle => isArabic
      ? 'اختر نوع الحساب؛ لكل نوع بياناته وواجهته.'
      : 'Choose an account type; each one has its own fields.';
  String get authDonor => isArabic ? 'متبرع' : 'Donor';
  String get authDonorHint => isArabic
      ? 'تصفّح الحالات وتابع تبرعاتك.'
      : 'Browse cases and track your donations.';
  String get authCharity => isArabic ? 'جمعية' : 'Charity';
  String get authCharityHint => isArabic
      ? 'سجل الأسر بانتظار اعتماد الإدارة.'
      : 'Household registry access after admin approval.';
  String authStepOf(int step, int total) =>
      isArabic ? 'الخطوة $step من $total' : 'Step $step of $total';
  String get authStepType => isArabic ? 'نوع الحساب' : 'Account type';
  String get authStepAccount => isArabic ? 'الحساب' : 'Account';
  String get authStepExtra => isArabic ? 'التفاصيل' : 'Details';
  String get authStepVerification => isArabic ? 'التحقق' : 'Verification';
  String get authStepConfirmation => isArabic ? 'التأكيد' : 'Confirmation';
  String get authVerificationTitle =>
      isArabic ? 'عنوان التحقق' : 'Verification title';
  String get authVerificationSubtitle =>
      isArabic ? 'تفاصيل التحقق' : 'Verification subtitle';
  String get authDetailsTitle => isArabic ? 'بيانات الحساب' : 'Account details';
  String get authDetailsSubtitle => isArabic
      ? 'أكمل البيانات الأساسية لإنشاء الحساب.'
      : 'Complete the basics to create your account.';
  String get authExtraTitle =>
      isArabic ? 'بيانات إضافية' : 'Additional details';
  String get authExtraSubtitle => isArabic
      ? 'أكمل التفاصيل المتبقية ثم أنشئ حسابك.'
      : 'Complete the remaining details and create your account.';
  String get authChangeType =>
      isArabic ? 'تغيير نوع الحساب' : 'Change account type';
  String get authAccountSection =>
      isArabic ? 'بيانات الدخول' : 'Sign-in details';
  String get authDonorSection => isArabic ? 'بيانات المتبرع' : 'Donor details';
  String get authVerificationSection =>
      isArabic ? 'قسم التحقق' : 'Verification section';
  String get authCharitySection =>
      isArabic ? 'بيانات الجمعية' : 'Charity details';
  String get authInterests =>
      isArabic ? 'اهتمامات التبرع' : 'Donation interests';
  String get authInterestsHint => isArabic
      ? 'اختر ما يناسبك (اختياري).'
      : 'Pick what suits you (optional).';
  String get authShowName =>
      isArabic ? 'إظهار اسمي في التبرعات' : 'Show my name on donations';
  String get authShowNameHint => isArabic
      ? 'عند الإخفاء يظهر اسم «متبرع».'
      : 'When hidden, donations display “Donor”.';
  String get authDateOfBirth => isArabic ? 'تاريخ الميلاد' : 'Date of birth';
  String get authGender => isArabic ? 'النوع' : 'Gender';
  String get authMale => isArabic ? 'ذكر' : 'Male';
  String get authFemale => isArabic ? 'أنثى' : 'Female';
  String get authOrgNameAr =>
      isArabic ? 'اسم الجمعية بالعربية' : 'Charity name in Arabic';
  String get authOrgNameArHint =>
      isArabic ? 'مثال: جمعية الخير' : 'For example: Al Khair Charity';
  String get authOrgNameEn =>
      isArabic ? 'اسم الجمعية بالإنجليزية' : 'Charity name in English';
  String get authOrgAddress =>
      isArabic ? 'العنوان التفصيلي' : 'Detailed address';
  String get authOrgAddressHint => isArabic
      ? 'الشارع والمبنى وعلامة مميزة'
      : 'Street, building and a landmark';
  String get authCharityNote => isArabic
      ? 'سيُنشأ ملف الجمعية بحالة «قيد الاعتماد» حتى تعتمده الإدارة.'
      : 'Your charity profile is created as “pending” until an admin approves it.';
  String get authOrgLogo => isArabic ? 'شعار الجمعية' : 'Charity logo';
  String get authOrgLogoHint =>
      isArabic ? 'صورة واضحة بصيغة PNG أو JPG' : 'A clear PNG or JPG image';
  String get authAddLogo => isArabic ? 'إضافة الشعار' : 'Add logo';
  String get authChangeLogo => isArabic ? 'تغيير الشعار' : 'Change logo';
  String get authOrgContactEmail =>
      isArabic ? 'بريد التواصل للجمعية' : 'Charity contact email';
  String get authOrgContactEmailHint => isArabic
      ? 'يظهر للمتبرعين بعد اعتماد الجمعية'
      : 'Shown to donors after the charity is approved';
  String get authRemoveLogo => isArabic ? 'إزالة الشعار' : 'Remove logo';
  String get authLogoUploaded =>
      isArabic ? 'تم رفع الشعار بنجاح' : 'Logo uploaded successfully';
  String get authUseCurrentLocation =>
      isArabic ? 'استخدم موقعي الحالي' : 'Use my current location';
  String get authLocationFilled => isArabic
      ? 'تم تعبئة العنوان من موقعك الحالي.'
      : 'Address filled from your current location.';
  String get authLocationUnavailable => isArabic
      ? 'تعذّر تحديد موقعك. أدخل العنوان يدوياً.'
      : 'Could not detect your location. Enter the address manually.';
  String get authLocationDenied => isArabic
      ? 'تم رفض إذن الموقع. فعّله من إعدادات الجهاز أو أدخل العنوان يدوياً.'
      : 'Location permission denied. Enable it in settings or enter the address manually.';
  String get authAddressOrLocationRequired => isArabic
      ? 'أدخل العنوان التفصيلي أو استخدم موقعك الحالي'
      : 'Enter the address or use your current location';
  String get authDonationSection =>
      isArabic ? 'بيانات التبرّع' : 'Donation details';
  String get authWebsiteUrl =>
      isArabic ? 'الموقع الإلكتروني / فيسبوك' : 'Website / Facebook';
  String get authWebsiteUrlHint => 'https://example.com';
  String get authInvalidUrl => isArabic
      ? 'أدخل رابطاً صحيحاً يبدأ بـ http أو https'
      : 'Enter a valid http/https URL';
  String get authBankName => isArabic ? 'اسم البنك' : 'Bank name';
  String get authBankAccountNumber =>
      isArabic ? 'رقم الحساب البنكي' : 'Bank account number';
  String get authBankRequired =>
      isArabic ? 'اختر البنك أولاً' : 'Select the bank first';
  String get authBankAccountRequired =>
      isArabic ? 'أدخل رقم الحساب البنكي' : 'Enter the bank account number';
  String get authBankAccountInvalid => isArabic
      ? 'رقم الحساب يجب أن يكون 8 أرقام على الأقل'
      : 'Account number must be at least 8 digits';
  String get authBankDataHint => isArabic
      ? 'تبقى بيانات البنك مخفية عن المتبرعين حتى اعتماد الجمعية.'
      : 'Bank details stay hidden from donors until the charity is approved.';
  String get authStatusTitle => isArabic ? 'حالة الجمعية' : 'Charity status';
  String get authStatusActive => isArabic ? 'نشطة' : 'Active';
  String get authStatusInactive => isArabic ? 'غير نشطة' : 'Not active';
  String get authStatusHint => isArabic
      ? 'يمكن للجمعيات النشطة استقبال التبرعات وعرض بياناتها.'
      : 'Active charities can receive donations and display their profile.';
  String get authTerms => isArabic
      ? 'أوافق على الشروط وسياسة الخصوصية'
      : 'I accept the terms and privacy policy';
  String get authTermsSection =>
      isArabic ? 'الشروط والأحكام' : 'Terms and conditions';
  String get authSubmit => isArabic ? 'إنشاء الحساب' : 'Create account';
  String get authHaveAccount =>
      isArabic ? 'لديك حساب بالفعل؟' : 'Already have an account?';

  // Signed-in panel.
  String get authSignedInTitle => isArabic ? 'تم تسجيل الدخول' : 'Signed in';
  String authWelcomeName(String name) =>
      isArabic ? 'أهلاً، $name' : 'Welcome, $name';
  String get authSignedInAs => isArabic ? 'الحساب الحالي' : 'Current account';
  String get authAccountType => isArabic ? 'نوع الحساب' : 'Account type';
  String get authPendingTitle =>
      isArabic ? 'الجمعية قيد الاعتماد' : 'Charity pending approval';
  String get authPendingBody => isArabic
      ? 'تم حفظ بيانات الجمعية بنجاح، وسيتم تفعيل الوصول بعد مراجعة الإدارة.'
      : 'Your charity details are saved; registry access unlocks after admin review.';
  String get authSignOut => isArabic ? 'تسجيل الخروج' : 'Sign out';

  // Password reset.
  String get authResetTitle =>
      isArabic ? 'إعادة تعيين كلمة المرور' : 'Reset password';
  String get authResetSubtitle => isArabic
      ? 'أدخل بريدك وسنرسل لك رابط إعادة التعيين.'
      : 'Enter your email and we will send a reset link.';
  String get authSendReset => isArabic ? 'إرسال الرابط' : 'Send reset link';
  String get authResetSentTitle =>
      isArabic ? 'تحقق من بريدك' : 'Check your inbox';
  String get authResetNeutral => isArabic
      ? 'لو البريد مسجل في وصل، هيوصلك رابط إعادة تعيين كلمة المرور.'
      : 'If the email is registered with WASL, a password reset link will be sent.';
  String get authBackToSignIn =>
      isArabic ? 'العودة لتسجيل الدخول' : 'Back to sign in';

  // Validation.
  String get authNameRequired => isArabic ? 'الاسم مطلوب' : 'Name is required';
  String get authEmailRequired =>
      isArabic ? 'البريد الإلكتروني مطلوب' : 'Email is required';
  String get authEmailInvalid => isArabic
      ? 'أدخل بريداً إلكترونياً صحيحاً'
      : 'Enter a valid email address';
  String get authPasswordRequired =>
      isArabic ? 'كلمة المرور مطلوبة' : 'Password is required';
  String get authPasswordShort => isArabic
      ? 'كلمة المرور ضعيفة. استخدم 8 أحرف على الأقل مع حرف كبير وصغير ورقم ورمز.'
      : 'Weak password. Use 8+ characters with upper and lower case, a number and a symbol.';
  String get authPasswordMismatch =>
      isArabic ? 'كلمتا المرور غير متطابقتين' : 'Passwords do not match';
  String get authPasswordValidator =>
      isArabic ? 'كلمة المرور ضعيفة' : 'Weak password';
  String get authPasswordRequirements => isArabic
      ? 'كلمة المرور يجب أن تحتوي على: 8 أحرف على الأقل، حرف كبير، رقم، رمز خاص'
      : 'Password must be: at least 8 characters, 1 uppercase, 1 number, 1 special character';
  String get authPhoneRequired =>
      isArabic ? 'رقم الهاتف مطلوب' : 'Phone number is required';
  String get authPhoneInvalid => isArabic
      ? 'أدخل رقم هاتف مصري صحيح (11 رقماً)'
      : 'Enter a valid Egyptian phone number (11 digits)';
  String get authGovernorateRequired =>
      isArabic ? 'المحافظة مطلوبة' : 'Governorate is required';
  String get authCityRequired =>
      isArabic ? 'المدينة مطلوبة' : 'City is required';
  String get authTermsRequired => isArabic
      ? 'يجب الموافقة على الشروط والخصوصية'
      : 'You must accept the terms and privacy policy';
  String get authDobRequired =>
      isArabic ? 'تاريخ الميلاد مطلوب' : 'Date of birth is required';
  String get authDobFuture => isArabic
      ? 'تاريخ الميلاد لا يكون في المستقبل'
      : 'Date of birth cannot be in the future';
  String get authGenderRequired => isArabic ? 'اختر النوع' : 'Select a gender';
  String get authOrgNameRequired =>
      isArabic ? 'اسم الجمعية مطلوب' : 'Charity name is required';
  String get authOrgAddressRequired =>
      isArabic ? 'العنوان مطلوب' : 'Address is required';
  String get authContactEmailInvalid =>
      isArabic ? 'أدخل بريد تواصل صحيحاً' : 'Enter a valid contact email';

  /// Localized failure text for a repository error code.
  String authError(String? code) => switch (code) {
    'invalid_email' => authEmailInvalid,
    'user_disabled' =>
      isArabic
          ? 'تم تعطيل هذا الحساب. تواصل مع الدعم.'
          : 'This account is disabled. Contact support.',
    'invalid_credentials' =>
      isArabic ? 'بيانات الدخول غير صحيحة' : 'Incorrect email or password',
    'email_in_use' =>
      isArabic
          ? 'هذا البريد مسجّل بالفعل. جرّب تسجيل الدخول.'
          : 'This email is already registered. Try signing in.',
    'weak_password' => authPasswordShort,
    'operation_not_allowed' =>
      isArabic
          ? 'تسجيل الدخول بالبريد غير مفعّل حالياً.'
          : 'Email sign-in is not enabled right now.',
    'too_many_requests' =>
      isArabic
          ? 'محاولات كثيرة. حاول مرة أخرى بعد قليل.'
          : 'Too many attempts. Try again in a moment.',
    'network' =>
      isArabic
          ? 'تعذّر الاتصال. تحقق من الإنترنت وحاول مجدداً.'
          : 'Connection failed. Check your internet and try again.',
    'requires_recent_login' =>
      isArabic
          ? 'أعد تسجيل الدخول ثم حاول مجدداً.'
          : 'Sign in again and retry.',
    'permission_denied' =>
      isArabic
          ? 'لا تملك صلاحية لهذا الإجراء.'
          : 'You do not have permission for this action.',
    'profile_write_failed' =>
      isArabic
          ? 'تم إنشاء الحساب لكن تعذّر حفظ الملف. حاول مجدداً.'
          : 'The account was created but its profile could not be saved. Try again.',
    'account_suspended' =>
      isArabic
          ? 'تم إيقاف هذا الحساب. تواصل مع إدارة التطبيق.'
          : 'This account is suspended. Contact the app administration.',
    'charity_suspended' =>
      isArabic
          ? 'الجمعية اللي بتشتغل فيها موقوفة حالياً من إدارة التطبيق، فمش هتقدر تدخل لحد ما تتفعّل تاني. تواصل مع مدير الجمعية.'
          : 'Your charity is currently stopped by the app administration, so you cannot sign in until it is active again. Contact your charity’s manager.',
    'staff_access_revoked' =>
      isArabic
          ? 'الجمعية أوقفت صلاحية هذا الحساب. تواصل مع مدير الجمعية.'
          : 'Your charity has turned off this account. Contact its manager.',
    'profile_missing' =>
      isArabic
          ? 'لا يوجد ملف تعريف لهذا الحساب. تواصل مع الدعم.'
          : 'No profile exists for this account. Contact support.',
    'firebase_unavailable' =>
      isArabic
          ? 'خدمة الحسابات غير مهيأة على هذا الجهاز.'
          : 'Account services are not configured on this device.',
    'cloudinary_not_configured' =>
      isArabic
          ? 'رفع الشعار غير مُعدّ في هذا الإصدار. يمكنك المتابعة بدون شعار.'
          : 'Logo upload is not set up in this build. You can continue without a logo.',
    'cloudinary_preset_invalid' =>
      isArabic
          ? 'إعدادات رفع الصور غير صحيحة (اسم الحساب أو الـ preset). يمكنك المتابعة بدون شعار.'
          : 'Image upload settings are wrong (cloud name or preset). You can continue without a logo.',
    'cloudinary_file_too_large' =>
      isArabic
          ? 'حجم الصورة كبير. اختر صورة أصغر أو تابع بدون شعار.'
          : 'The image is too large. Pick a smaller one or continue without a logo.',
    'cloudinary_network' =>
      isArabic
          ? 'تعذّر الاتصال لرفع الشعار. تأكد من الإنترنت وحاول مجدداً، أو تابع بدون شعار.'
          : 'Could not connect to upload the logo. Check the internet and retry, or continue without one.',
    'image_pick_failed' =>
      isArabic
          ? 'تعذّر فتح معرض الصور. تأكد من إذن الصور أو تابع بدون شعار.'
          : 'Could not open the photo gallery. Check photo permission or continue without a logo.',
    'cloudinary_upload_failed' =>
      isArabic
          ? 'تعذّر رفع الشعار. حاول مرة أخرى أو تابع بدون شعار.'
          : 'Could not upload the logo. Try again or continue without one.',
    'sign_out_failed' =>
      isArabic
          ? 'تعذّر تسجيل الخروج. حاول مجدداً.'
          : 'Could not sign out. Try again.',
    'backend' =>
      isArabic
          ? 'تعذّر إكمال العملية. حاول مجدداً.'
          : 'The operation could not be completed. Try again.',
    _ =>
      isArabic
          ? 'حدث خطأ غير متوقع. حاول مرة أخرى.'
          : 'Something went wrong. Please try again.',
  };
}
