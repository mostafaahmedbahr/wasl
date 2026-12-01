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
}