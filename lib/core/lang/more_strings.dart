import 'package:wasl/core/lang/app_strings.dart';

/// Bilingual copy for the "More" tab.
extension MoreStringsX on AppStrings {
  String get moreTitle => isArabic ? 'المزيد' : 'More';
  String get moreSubtitle => isArabic
      ? 'إدارة الحساب والإعدادات في مكان واحد.'
      : 'Your account and settings in one place.';

  // Identity card.
  String get moreEditCharity =>
      isArabic ? 'تعديل بيانات الجمعية' : 'Edit charity details';
  String get moreStatusApproved =>
      isArabic ? 'جمعية معتمدة' : 'Approved charity';
  String get moreStatusPending =>
      isArabic ? 'قيد مراجعة الإدارة' : 'Pending admin review';
  String get moreStatusRejected =>
      isArabic ? 'لم يتم الاعتماد' : 'Not approved';
  String get moreDonorBadge => isArabic ? 'متبرع' : 'Donor';
  String get moreAdminBadge => isArabic ? 'مسؤول التطبيق' : 'App admin';

  // Charity management.
  String get moreManageSection =>
      isArabic ? 'إدارة الجمعية' : 'Charity management';
  String get moreCharityData =>
      isArabic ? 'بيانات الجمعية والشعار' : 'Details & logo';
  String get moreCharityDataHint => isArabic
      ? 'الاسم، النبذة، التواصل، العنوان'
      : 'Name, about, contact, address';
  String get moreBankData =>
      isArabic ? 'بيانات التبرع والحساب البنكي' : 'Donation & bank details';
  String get moreBankDataHint => isArabic
      ? 'تتحدّث تلقائياً في الحالات المنشورة'
      : 'Synced to your published cases';
  String get moreNotifications => isArabic ? 'الإشعارات' : 'Notifications';
  String moreNotificationsHint(int unread) => unread == 0
      ? (isArabic ? 'لا جديد' : 'All caught up')
      : (isArabic ? '$unread إشعار جديد' : '$unread new');

  // Operations.
  String get moreOperationsSection => isArabic ? 'التشغيل' : 'Operations';
  String get moreCases => isArabic ? 'الحالات' : 'Cases';
  String get moreCasesHint => isArabic
      ? 'تسجيل ومتابعة ملفات الأسر'
      : 'Register and follow up households';
  String get moreDonations =>
      isArabic ? 'مراجعة التبرعات وأرشيفها' : 'Donation review & archive';
  String moreDonationsHint(int pending) => pending == 0
      ? (isArabic ? 'لا توجد تبرعات بانتظارك' : 'Nothing waiting')
      : (isArabic
            ? '$pending بانتظار المراجعة'
            : '$pending waiting for review');
  String get moreReports => isArabic ? 'التقارير والتصدير' : 'Reports & export';
  String get moreReportsHint =>
      isArabic ? 'أرقام الجمعية وملف Excel' : 'Figures and an Excel file';

  // Donor.
  String get moreMyDonations => isArabic ? 'تبرعاتي' : 'My donations';
  String get moreMyDonationsHint =>
      isArabic ? 'حالة كل تبرع وإيصاله' : 'The status of each donation';

  // Account.
  String get moreAccountSection => isArabic ? 'الحساب' : 'Account';
  String get moreProfileLinkTitle => isArabic ? 'الملف الشخصي' : 'Profile';
  String get moreProfileLinkHint =>
      isArabic ? 'عرض بيانات حسابك' : 'View your account details';

  // Preferences.
  String get morePreferencesSection => isArabic ? 'التفضيلات' : 'Preferences';
  String get moreLanguage => isArabic ? 'اللغة' : 'Language';
  String get moreSwitchLanguage => isArabic ? 'English' : 'العربية';

  // About.
  String get moreAboutSection => isArabic ? 'عن التطبيق' : 'About';
  String get moreVersion => isArabic ? 'الإصدار' : 'Version';
  String get moreAboutApp => isArabic ? 'عن وصل' : 'About WASL';
  String get moreAboutHint =>
      isArabic ? 'تعرّف على رسالة وصل' : 'Learn about the WASL mission';
  String get moreAboutBody => isArabic
      ? 'وصل منصة خيرية تربط الجمعيات والمتبرعين حول سجل أسر موثوق، '
            'لتصل المساعدة إلى مستحقيها بشفافية وكرامة.\n\n'
            'معاً... نصل للخير.'
      : 'WASL is a charity platform that connects charities and donors '
            'around one trusted household registry, so help reaches the '
            'people who need it with dignity and transparency.\n\n'
            'Together we reach good.';
  String get morePrivacy => isArabic ? 'الخصوصية والشروط' : 'Privacy & terms';
  String get morePrivacyHint => isArabic
      ? 'كيف نحمي بياناتك وبيانات الأسر'
      : 'How we protect your data and family privacy';
  String get morePrivacyBody => isArabic
      ? 'نحترم خصوصية الأسر وبياناتك. لا نعرض أرقاماً قومية كاملة، '
            'ولا تُشارك بياناتك إلا بالقدر اللازم لتقديم الخدمة.\n\n'
            'باستخدامك وصل فإنك توافق على استخدام بياناتك لتحسين '
            'تجربة التبرع وحماية سجل الأسر.'
      : 'We respect family and personal privacy. Full national IDs are '
            'never displayed, and your data is shared only as far as '
            'needed to provide the service.\n\n'
            'By using WASL you agree to the use of your data to improve '
            'the giving experience and protect the household registry.';

  // Sign out.
  String get moreSignOut => isArabic ? 'تسجيل الخروج' : 'Sign out';
  String get moreSignOutHint => isArabic
      ? 'إنهاء الجلسة على هذا الجهاز.'
      : 'End this session on this device.';
  String get moreSignOutConfirmTitle =>
      isArabic ? 'تسجيل الخروج؟' : 'Sign out?';
  String get moreSignOutConfirmBody => isArabic
      ? 'ستحتاج إلى إدخال بياناتك مرة أخرى للوصول إلى حسابك.'
      : 'You will need to enter your credentials again to access your account.';
  String get moreCancel => isArabic ? 'إلغاء' : 'Cancel';
  String get moreClose => isArabic ? 'إغلاق' : 'Close';
}
