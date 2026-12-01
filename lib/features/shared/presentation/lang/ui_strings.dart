/// Feature copy for the donor and organization surfaces.
/// Kept beside the UI slice; ARB migration can follow feature by feature.
class UiStrings {
  const UiStrings(this.isArabic);

  final bool isArabic;

  String _t(String ar, String en) => isArabic ? ar : en;

  // Navigation
  String get navHome => _t('الرئيسية', 'Home');
  String get navCases => _t('الحالات', 'Cases');
  String get navDonations => _t('تبرعاتي', 'My donations');
  String get navProfile => _t('الملف الشخصي', 'Profile');
  String get navProfileShort => _t('حسابي', 'Account');
  String get donorSpaceLabel => _t('مساحة المتبرع', 'Donor space');
  String get orgSpaceLabel => _t('مساحة الجمعية', 'Organization space');
  String get navDashboard => _t('لوحة التحكم', 'Dashboard');
  String get navHouseholds => _t('الأسر', 'Households');
  String get navNeeds => _t('الاحتياجات', 'Needs');
  String get navAid => _t('المساعدات', 'Aid');
  String get navRequests => _t('طلبات التعديل', 'Edit requests');
  String get navReports => _t('التقارير', 'Reports');
  String get navNotifications => _t('الإشعارات', 'Notifications');
  String get navSettings => _t('الإعدادات', 'Settings');
  String get navGroupOverview => _t('نظرة عامة', 'Overview');
  String get navGroupRegistry => _t('السجل', 'Registry');
  String get navGroupOperations => _t('العمليات', 'Operations');
  String get navGroupInsights => _t('المتابعة', 'Insights');
  String get navMore => _t('المزيد', 'More');

  // Common
  String get viewAll => _t('عرض الكل', 'View all');
  String get search => _t('بحث', 'Search');
  String get details => _t('التفاصيل', 'Details');
  String get add => _t('إضافة', 'Add');
  String get cancel => _t('إلغاء', 'Cancel');
  String get save => _t('حفظ', 'Save');
  String get all => _t('الكل', 'All');
  String get close => _t('إغلاق', 'Close');
  String get export => _t('تصدير', 'Export');
  String get noResults => _t('لا توجد نتائج مطابقة', 'No matching results');
  String get noResultsHint =>
      _t('جرّب تعديل البحث أو التصفية.', 'Try changing the search or filter.');
  String get privacyNote => _t(
    'بيانات الأسر معروضة بصورة مُجمّعة ومحمية.',
    'Family data is shown aggregated and protected.',
  );
  String get maskedIdHint =>
      _t('آخر 4 أرقام من الرقم القومي', 'Last 4 national ID digits');

  // Donor home
  String get homeGreeting => _t('أهلاً بعودتك', 'Welcome back');
  String get homeSubtitle => _t(
    'مساهمتك الصغيرة تصنع فرقاً حقيقياً في حياة أسرة.',
    'Your small contribution makes a real difference for a family.',
  );
  String get homeFeatured => _t('الحالات المميزة', 'Featured cases');
  String get homeMostNeedy => _t('الأكثر احتياجاً', 'Most in need');
  String get homeCategories => _t('تصنيفات المساعدات', 'Aid categories');
  String get homeImpact => _t('أثر تبرعاتك', 'Your donation impact');
  String get homeTotalDonated => _t('إجمالي تبرعاتك', 'Total donated');
  String get homeCasesSupported => _t('حالات دعمتها', 'Cases supported');
  String get homeFamiliesReached => _t('أسر وصلها الدعم', 'Families reached');
  String get homeBrowseCases => _t('تصفّح الحالات', 'Browse cases');
  String get homeMyDonations => _t('متابعة تبرعاتي', 'Track donations');
  String get homeImpactNote => _t(
    'يُحدَّث الأثر بعد اعتماد الجمعية للإيصال.',
    'Impact updates after the charity verifies your receipt.',
  );
  String get homeHeroBadge => _t('شريك في الخير', 'Giving partner');

  // Donor cases
  String get casesTitle => _t('حالات تحتاج دعمك', 'Cases needing support');
  String get casesSubtitle => _t(
    'حالات معتمدة ومنشورة من جمعيات موثوقة.',
    'Approved cases published by verified charities.',
  );
  String get casesSearchHint => _t('ابحث عن حالة أو مدينة...', 'Search a case or city...');
  String get casesUrgentOnly => _t('الأكثر احتياجاً', 'Most in need');
  String get caseRaised => _t('تم جمعها', 'Raised');
  String get caseTarget => _t('المطلوب', 'Target');
  String get caseFamilies => _t('أسرة مستفيدة', 'Families');
  String get caseDaysLeft => _t('يوم متبقي', 'days left');
  String get donateNow => _t('تبرع الآن', 'Donate now');
  String get donateSoon => _t(
    'بوابة الدفع ستُضاف في المرحلة القادمة.',
    'Payment gateway will be added in the next phase.',
  );
  String get caseStory => _t('قصة الحالة', 'Case story');
  String get caseNeedList => _t('الاحتياجات المطلوبة', 'Required items');

  // Donor donations
  String get donationsTitle => _t('تبرعاتي', 'My donations');
  String get donationsSubtitle => _t(
    'سجل كامل لتبرعاتك وأثرها وإيصالاتها.',
    'A full record of your donations, impact and receipts.',
  );
  String get donationsVerified => _t('معتمدة', 'Verified');
  String get donationsPending => _t('قيد الاعتماد', 'Pending');
  String get donationsTotal => _t('إجمالي التبرعات', 'Total given');
  String get donationsCount => _t('عدد التبرعات', 'Donations');
  String get donationsReceipts => _t('إيصالات معتمدة', 'Verified receipts');
  String get donationNumber => _t('رقم التبرع', 'Donation no.');
  String get donationDate => _t('التاريخ', 'Date');
  String get donationAmount => _t('المبلغ', 'Amount');
  String get donationMethod => _t('وسيلة الدفع', 'Payment method');
  String get donationCase => _t('الحالة', 'Case');
  String get donationImpact => _t('أثر مساهمتك', 'Your impact');
  String get receiptNumber => _t('رقم الإيصال', 'Receipt no.');
  String get downloadReceipt => _t('الإيصال', 'Receipt');
  String get donationTimeline => _t('مسار التبرع', 'Donation timeline');
  String get timelineSubmitted => _t('تم إرسال الإيصال', 'Receipt submitted');
  String get timelineApproved => _t('اعتمدته الجمعية', 'Verified by charity');
  String get timelineDelivered => _t('وصل الدعم للمستفيد', 'Aid delivered');
  String get donationsEmpty => _t(
    'لم تسجّل تبرعات بعد. ابدأ من الحالات المميزة.',
    'No donations yet. Start with a featured case.',
  );
  String get receiptSoon => _t(
    'سيكون الإيصال متاحاً للتنزيل بعد اعتماده.',
    'Receipt download opens after verification.',
  );

  // Donor profile
  String get profileTitle => _t('الملف الشخصي', 'Profile');
  String get profileMemberSince => _t('عضو منذ', 'Member since');
  String get profileLanguage => _t('اللغة', 'Language');
  String get profileTheme => _t('المظهر', 'Appearance');
  String get profileNotifications => _t('تنبيهات التبرعات', 'Donation alerts');
  String get profilePrivacy => _t('الخصوصية والأمان', 'Privacy & security');
  String get profilePrivacyHint => _t(
    'لا تظهر بيانات الأسر كاملة للمتبرعين.',
    'Full family records are never shown to donors.',
  );
  String get profileDarkTheme => _t('داكن', 'Dark');
  String get profileLightTheme => _t('فاتح', 'Light');
  String get profileSwitchLanguage => _t('English', 'العربية');
  String get profileSignOut => _t('تسجيل الخروج', 'Sign out');

  // Organization dashboard
  String get dashSubtitle => _t(
    'ملخص حركة الجمعية اليوم على منصة وصل.',
    'A snapshot of your charity activity on WASL.',
  );
  String get dashFamilies => _t('إجمالي الأسر', 'Total families');
  String get dashActiveCases => _t('الحالات النشطة', 'Active cases');
  String get dashOpenNeeds => _t('الاحتياجات المفتوحة', 'Open needs');
  String get dashTotalAid => _t('إجمالي المساعدات', 'Total aid');
  String get dashLatestActivity => _t('آخر الأنشطة', 'Latest activity');
  String get dashQuickActions => _t('وصول سريع', 'Quick actions');
  String get dashAidThisMonth => _t('مساعدات هذا الشهر', 'Aid this month');
  String get dashApprovalQueue => _t('بانتظار المراجعة', 'Awaiting review');
  String get dashTrendNote => _t(
    'الأرقام تجريبية وتُربط بالبيانات الفعلية لاحقاً.',
    'Figures are demo data and will be linked later.',
  );

  // Households
  String get householdsSubtitle => _t(
    'سجل موثوق للأسر وأفرادها ومستندات التحقق.',
    'A trusted registry of families, members and documents.',
  );
  String get householdsSearchHint => _t('ابحث بالاسم أو آخر 4 أرقام...', 'Search by name or last 4 digits...');
  String get householdsAdd => _t('إضافة أسرة', 'Add household');
  String get householdsVerified => _t('موثّقة', 'Verified');
  String get householdsPending => _t('قيد التحقق', 'Pending');
  String get householdsMembers => _t('أفراد الأسرة', 'Family members');
  String get householdsDocuments => _t('المستندات والتحقق', 'Documents & verification');
  String get householdsReference => _t('رقم الملف', 'File reference');
  String get householdsHead => _t('رب الأسرة', 'Household head');
  String get householdsCity => _t('المدينة', 'City');
  String get householdsPhone => _t('رقم التواصل', 'Contact');
  String get householdsNotes => _t('ملاحظات', 'Notes');
  String get householdsAddTitle => _t('إضافة أسرة جديدة', 'Add a household');
  String get householdsCreated => _t('تمت إضافة الأسرة', 'Household added');
  String get fieldName => _t('اسم رب الأسرة', 'Head name');
  String get fieldIdLast4 => _t('آخر 4 أرقام من الرقم القومي', 'National ID last 4 digits');
  String get fieldCity => _t('المدينة', 'City');
  String get fieldMembers => _t('عدد الأفراد', 'Members count');
  String get fieldPhone => _t('رقم التواصل', 'Contact number');

  // Organization cases
  String get orgCasesSubtitle => _t(
    'من الحالة الجديدة حتى النشر للمتبرعين.',
    'From a new case to donor publication.',
  );
  String get statusNew => _t('جديدة', 'New');
  String get statusReview => _t('قيد المراجعة', 'In review');
  String get statusApproved => _t('معتمدة', 'Approved');
  String get statusPublished => _t('منشورة', 'Published');
  String get statusClosed => _t('مغلقة', 'Closed');
  String get orgCaseHousehold => _t('الأسرة', 'Household');
  String get orgCaseNeeds => _t('الاحتياجات', 'Needs');
  String get orgCaseCreated => _t('تاريخ الإنشاء', 'Created');
  String get orgCaseOwner => _t('الجمعية المالكة', 'Owner charity');
  String get orgCasePublish => _t('نشر للمتبرعين', 'Publish to donors');
  String get orgCasePublishedToast => _t('تم نشر الحالة', 'Case published');
  String get orgCaseReviewToast => _t('تم تحويل الحالة للمراجعة', 'Case sent to review');

  // Needs
  String get needsSubtitle => _t(
    'احتياجات الأسر وأولوياتها ومتابعة التغطية.',
    'Household needs, priorities and fulfilment tracking.',
  );
  String get needsAdd => _t('إضافة احتياج', 'Add need');
  String get needsPriority => _t('الأولوية', 'Priority');
  String get needsRequired => _t('المطلوب', 'Required');
  String get needsCollected => _t('المتحصّل', 'Collected');
  String get needsRemaining => _t('المتبقي', 'Remaining');
  String get needsHousehold => _t('الأسرة', 'Household');
  String get needsAddTitle => _t('إضافة احتياج جديد', 'Add a need');
  String get needsCreated => _t('تمت إضافة الاحتياج', 'Need added');
  String get fieldTitle => _t('عنوان الاحتياج', 'Need title');
  String get fieldCategory => _t('التصنيف', 'Category');
  String get fieldPriority => _t('الأولوية', 'Priority');
  String get fieldRequired => _t('القيمة المطلوبة', 'Required amount');

  // Aid
  String get aidSubtitle => _t(
    'توثيق كل مساعدة وصلت إلى الأسرة ومتابعة توزيعها.',
    'Record every aid delivery and follow its distribution.',
  );
  String get aidRecord => _t('تسجيل مساعدة', 'Record aid');
  String get aidBeneficiaries => _t('المستفيدون', 'Beneficiaries');
  String get aidValue => _t('القيمة', 'Value');
  String get aidDate => _t('التاريخ', 'Date');
  String get aidDistribution => _t('متابعة التوزيع', 'Distribution tracking');
  String get aidAddTitle => _t('تسجيل مساعدة جديدة', 'Record new aid');
  String get aidCreated => _t('تم تسجيل المساعدة', 'Aid recorded');
  String get fieldType => _t('نوع المساعدة', 'Aid type');
  String get fieldHouseholdRef => _t('رقم ملف الأسرة', 'Household reference');
  String get fieldValue => _t('القيمة أو الكمية', 'Value or quantity');

  // Modification requests
  String get requestsSubtitle => _t(
    'طلبات تعديل بيانات الأسر بين الجمعيات.',
    'Household data edit requests between charities.',
  );
  String get requestsIncoming => _t('الواردة', 'Incoming');
  String get requestsSent => _t('المرسلة', 'Sent');
  String get requestsPending => _t('بانتظار الموافقة', 'Pending');
  String get requestsApprovedLabel => _t('موافق عليها', 'Approved');
  String get requestsRejectedLabel => _t('مرفوضة', 'Rejected');
  String get requestsField => _t('البيانات المطلوب تعديلها', 'Field to update');
  String get requestsOldValue => _t('القيمة الحالية', 'Current value');
  String get requestsNewValue => _t('القيمة الجديدة', 'Proposed value');
  String get requestsRequester => _t('مقدم الطلب', 'Requested by');
  String get requestsApprove => _t('موافقة', 'Approve');
  String get requestsReject => _t('رفض', 'Reject');
  String get requestsApprovedToast => _t('تمت الموافقة على الطلب', 'Request approved');
  String get requestsRejectedToast => _t('تم رفض الطلب', 'Request rejected');
  String get requestsCreate => _t('طلب تعديل', 'New request');
  String get requestsCreateTitle => _t('طلب تعديل بيانات أسرة', 'Request a household edit');
  String get requestsCreated => _t('تم إرسال الطلب', 'Request sent');
  String get fieldOldValue => _t('القيمة الحالية', 'Current value');
  String get fieldNewValue => _t('القيمة الجديدة', 'Proposed value');

  // Reports
  String get reportsSubtitle => _t(
    'تقارير مختصرة عن الأسر والمساعدات والاحتياجات.',
    'Concise reports on families, aid and needs.',
  );
  String get reportsFamilies => _t('الأسر', 'Families');
  String get reportsAid => _t('المساعدات', 'Aid');
  String get reportsNeeds => _t('الاحتياجات', 'Needs');
  String get reportsDonations => _t('التبرعات', 'Donations');
  String get reportsSummary => _t('ملخص الفترة', 'Period summary');
  String get reportsByCategory => _t('حسب التصنيف', 'By category');
  String get reportsTotal => _t('الإجمالي', 'Total');
  String get reportsGenerated => _t('تم تجهيز التقرير', 'Report ready');
  String get periodWeek => _t('أسبوع', 'Week');
  String get periodMonth => _t('شهر', 'Month');
  String get periodYear => _t('سنة', 'Year');

  // Notifications
  String get notificationsSubtitle => _t(
    'كل ما يحتاج انتباهك في مكان واحد.',
    'Everything that needs your attention in one place.',
  );
  String get notificationsUnread => _t('غير مقروءة', 'Unread');
  String get notificationsMarkAll => _t('تعليم الكل كمقروء', 'Mark all read');
  String get notificationsEmpty => _t('لا توجد إشعارات جديدة', 'No new notifications');

  // Settings
  String get settingsSubtitle => _t(
    'بيانات الجمعية وتفضيلات الحساب.',
    'Organization details and account preferences.',
  );
  String get settingsOrgInfo => _t('بيانات الجمعية', 'Organization');
  String get settingsOrgName => _t('اسم الجمعية', 'Name');
  String get settingsOrgId => _t('رقم الجمعية', 'ID');
  String get settingsMembers => _t('أعضاء الفريق', 'Team members');
  String get settingsPreferences => _t('التفضيلات', 'Preferences');
  String get settingsAlerts => _t('تنبيهات الحالات', 'Case alerts');
  String get settingsAlertsHint => _t(
    'إشعار فوري عند تغيير حالة أو طلب تعديل.',
    'Instant alerts for case changes and edit requests.',
  );
  String get settingsPrivacy => _t('الخصوصية', 'Privacy');
  String get settingsPrivacyHint => _t(
    'إخفاء بيانات الأسر الحساسة افتراضياً.',
    'Sensitive family data is hidden by default.',
  );
  String get settingsAbout => _t('عن وصل', 'About WASL');
  String get settingsVersion => _t('الإصدار 1.0.0', 'Version 1.0.0');

  /// Shared status/category/priority vocabulary used by demo models.
  String label(String key) => switch (key) {
        'all' => all,
        'new' => statusNew,
        'review' => statusReview,
        'approved' => statusApproved,
        'published' => statusPublished,
        'closed' => statusClosed,
        'verified' => donationsVerified,
        'pending' => donationsPending,
        'rejected' => requestsRejectedLabel,
        'incoming' => requestsIncoming,
        'sent' => requestsSent,
        'delivered' => _t('تم التسليم', 'Delivered'),
        'inProgress' => _t('قيد التوزيع', 'In progress'),
        'planned' => _t('مخطط', 'Planned'),
        'fulfilled' => _t('مكتمل', 'Fulfilled'),
        'high' => _t('عالية', 'High'),
        'medium' => _t('متوسطة', 'Medium'),
        'low' => _t('منخفضة', 'Low'),
        'food' => _t('غذاء', 'Food'),
        'shelter' => _t('إيواء', 'Shelter'),
        'medical' => _t('علاج', 'Medical'),
        'education' => _t('تعليم', 'Education'),
        'cash' => _t('دعم نقدي', 'Cash support'),
        'week' => periodWeek,
        'month' => periodMonth,
        'year' => periodYear,
        _ => key,
      };
}
