import 'package:wasl/core/lang/app_strings.dart';

/// Bilingual copy for the bottom navigation shell and its placeholder screens.
///
/// Feature-specific strings live inside the feature until the project moves to
/// generated ARB localizations.
extension BottomNavStringsX on AppStrings {
  String get bottomNavHome => isArabic ? 'الرئيسية' : 'Home';
  String get bottomNavCases => isArabic ? 'الحالات' : 'Cases';
  String get bottomNavDonations => isArabic ? 'التبرعات' : 'Donations';
  String get bottomNavMore => isArabic ? 'المزيد' : 'More';
  String get bottomNavDashboard => isArabic ? 'لوحة التحكم' : 'Dashboard';
  String get bottomNavReports => isArabic ? 'التقارير' : 'Reports';
  String get bottomNavAdminOverview => isArabic ? 'نظرة عامة' : 'Overview';
  String get bottomNavAdminCharities => isArabic ? 'الجمعيات' : 'Charities';
  String get bottomNavAdminCases => isArabic ? 'كل الحالات' : 'All cases';
  String get bottomNavAdminUsers => isArabic ? 'المستخدمون' : 'Users';
}
