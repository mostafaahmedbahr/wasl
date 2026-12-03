import 'package:wasl/core/lang/app_strings.dart';

/// Bilingual copy for the profile feature.
///
/// Kept inside the feature until the project moves to generated ARB files.
extension ProfileStringsX on AppStrings {
  String get profileTitle => isArabic ? 'الملف الشخصي' : 'Profile';

  String get profileDonor => isArabic ? 'متبرع' : 'Donor';
  String get profileCharity => isArabic ? 'جمعية' : 'Charity';

  String get profilePhone => isArabic ? 'رقم الهاتف' : 'Phone';
  String get profileGovernorate => isArabic ? 'المحافظة' : 'Governorate';
  String get profileArea => isArabic ? 'المدينة / المنطقة' : 'City / area';
  String get profileDateOfBirth => isArabic ? 'تاريخ الميلاد' : 'Date of birth';
  String get profileGender => isArabic ? 'النوع' : 'Gender';
  String get profileMale => isArabic ? 'ذكر' : 'Male';
  String get profileFemale => isArabic ? 'أنثى' : 'Female';
  String get profileInterests =>
      isArabic ? 'اهتمامات التبرع' : 'Donation interests';
  String get profileNoInterests =>
      isArabic ? 'لم تُضف اهتمامات بعد.' : 'No interests added yet.';
  String get profileDonationVisibility =>
      isArabic ? 'الاسم في التبرعات' : 'Name on donations';
  String get profileNameShown => isArabic ? 'ظاهر' : 'Shown';
  String get profileNameHidden => isArabic ? 'مخفي' : 'Hidden';
  String get profileOrganization => isArabic ? 'الجمعية' : 'Charity';
  String get profileOrganizationContact =>
      isArabic ? 'بريد التواصل' : 'Contact email';
  String get profileOrganizationAddress =>
      isArabic ? 'عنوان الجمعية' : 'Charity address';
  String get profileNoDetails =>
      isArabic ? 'لا توجد تفاصيل إضافية بعد.' : 'No extra details yet.';

  String get profileStatusActive => isArabic ? 'نشط' : 'Active';
  String get profileStatusPending =>
      isArabic ? 'قيد الاعتماد' : 'Pending approval';
  String get profilePendingTitle =>
      isArabic ? 'الجمعية قيد الاعتماد' : 'Charity pending approval';
  String get profilePendingBody => isArabic
      ? 'تم حفظ بيانات الجمعية بنجاح، وسيتم تفعيل الوصول بعد مراجعة الإدارة.'
      : 'Your charity details are saved; access unlocks after admin review.';
  String get profileApprovedTitle =>
      isArabic ? 'الجمعية معتمدة' : 'Charity approved';
  String get profileApprovedBody => isArabic
      ? 'ملف الجمعية معتمد ويمكنه استقبال التبرعات.'
      : 'Your charity profile is approved and can receive donations.';
}
