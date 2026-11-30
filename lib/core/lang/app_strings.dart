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
  String get password => isArabic ? 'كلمة المرور' : 'Password';
  String get signIn => isArabic ? 'دخول' : 'Sign in';
  String get signOut => isArabic ? 'خروج' : 'Sign out';
  String get showPassword => isArabic ? 'إظهار كلمة المرور' : 'Show password';
  String get hidePassword => isArabic ? 'إخفاء كلمة المرور' : 'Hide password';
  String get welcome => isArabic ? 'مرحباً' : 'Welcome';
  String get signedInAs => isArabic ? 'مسجّل الدخول كـ' : 'Signed in as';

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
      ? 'تم إرسال رابط إعادة التعيين إلى بريدك.'
      : 'A password reset link has been sent to your email.';
  String get backToSignIn =>
      isArabic ? 'العودة لتسجيل الدخول' : 'Back to sign in';
  String get back => isArabic ? 'رجوع' : 'Back';
  String get haveAccount =>
      isArabic ? 'لديك حساب بالفعل؟' : 'Already have an account?';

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
