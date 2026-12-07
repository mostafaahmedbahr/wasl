import 'package:wasl/core/lang/app_strings.dart';

/// Bilingual copy for the donor's home: their giving at a glance (HOME-1).
extension DonorHomeStringsX on AppStrings {
  String donorHomeGreeting(String name) =>
      isArabic ? 'أهلاً $name' : 'Welcome, $name';
  String get donorHomeFallbackName => isArabic ? 'بيك' : 'back';
  String get donorHomeSubtitle => isArabic
      ? 'تبرعاتك وأثرها، أول بأول.'
      : 'Your giving and its impact, as it happens.';
  String get donorHomeConfirmedTotal =>
      isArabic ? 'تبرعاتك المعتمدة' : 'Confirmed giving';
  String get donorHomePending => isArabic ? 'قيد المراجعة' : 'In review';
  String get donorHomeCasesHelped =>
      isArabic ? 'حالات ساعدتها' : 'Cases helped';
  String get donorHomeCasesFunded =>
      isArabic ? 'حالات اكتملت' : 'Cases fully funded';
  String get donorHomeEgp => isArabic ? 'جنيه' : 'EGP';

  String get donorHomePendingTitle =>
      isArabic ? 'بانتظار مراجعة الجمعية' : 'Waiting for the charity';
  String get donorHomePendingHint => isArabic
      ? 'أول ما الجمعية تراجع الإيصال، الحالة هنا والشريط بيتحدّثوا لوحدهم.'
      : 'Once the charity checks the receipt, this and the progress bar update on their own.';
  String get donorHomeSupportedTitle =>
      isArabic ? 'حالات ساهمت فيها' : 'Cases you supported';
  String get donorHomeRecentTitle =>
      isArabic ? 'آخر التحديثات' : 'Latest updates';
  String get donorHomeSeeAll => isArabic ? 'كل تبرعاتي' : 'All my donations';
  String get donorHomeBrowse => isArabic ? 'تصفّح الحالات' : 'Browse cases';
  String get donorHomeEmptyTitle =>
      isArabic ? 'لسه ما تبرعتش' : 'No donations yet';
  String get donorHomeEmptyBody => isArabic
      ? 'اختار حالة، حوّل المبلغ، وارفع الإيصال. هتتابع أثر تبرعك من هنا.'
      : 'Pick a case, send the money and upload the receipt. You will follow its impact here.';
  String get donorHomeCaseFunded => isArabic ? 'المبلغ اكتمل' : 'Fully funded';
  String get donorHomeCaseDelivered =>
      isArabic ? 'تم توصيل المساعدة' : 'Aid delivered';
  String get donorHomeCaseClosed => isArabic ? 'الحالة اتقفلت' : 'Case closed';
  String get donorHomeCasePaused =>
      isArabic ? 'التبرعات متوقفة مؤقتاً' : 'Donations paused';
  String donorHomeYourShare(String amount) => isArabic
      ? 'مساهمتك المعتمدة: $amount جنيه'
      : 'Your confirmed share: $amount EGP';
  String get donorHomeError => isArabic
      ? 'تعذّر تحميل تبرعاتك. اسحب لتحديث الصفحة.'
      : 'Could not load your donations. Pull to refresh.';
}
