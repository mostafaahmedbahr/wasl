import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/lang/app_strings.dart';

/// Bilingual copy for the charity's "edit charity data" screen.
extension OrgProfileStringsX on AppStrings {
  String get orgProfileTitle => isArabic ? 'بيانات الجمعية' : 'Charity details';
  String get orgProfileSave => isArabic ? 'حفظ التعديلات' : 'Save changes';
  String get orgProfileSaved =>
      isArabic ? 'تم حفظ بيانات الجمعية' : 'Charity details saved';

  String get orgProfileLogoSection => isArabic ? 'الشعار' : 'Logo';
  String get orgProfileChangeLogo => isArabic ? 'تغيير الشعار' : 'Change logo';
  String get orgProfileAddLogo => isArabic ? 'إضافة شعار' : 'Add a logo';
  String get orgProfileRemoveLogo => isArabic ? 'إزالة' : 'Remove';

  String get orgProfileIdentitySection =>
      isArabic ? 'هوية الجمعية' : 'Identity';
  String get orgProfileAccountName =>
      isArabic ? 'اسم الحساب / المسؤول' : 'Account / contact name';
  String get orgProfileAbout => isArabic ? 'نبذة عن الجمعية' : 'About';
  String get orgProfileAboutHint => isArabic
      ? 'رسالة الجمعية ومجالات عملها في سطور'
      : 'Your mission and areas of work in a few lines';
  String orgProfileAboutTooLong(int max) =>
      isArabic ? 'النبذة لا تزيد عن $max حرف' : 'Keep it under $max characters';

  String get orgProfileContactSection => isArabic ? 'التواصل' : 'Contact';
  String get orgProfileContactPhone =>
      isArabic ? 'رقم التواصل مع المتبرعين' : 'Phone for donors';
  String get orgProfileContactPhoneHelp => isArabic
      ? 'بيظهر للمتبرع لما تحجزوا تبرعه العيني. لازم عشان تقدر تحجز.'
      : 'Shown to the donor when you claim their in-kind donation. Needed to claim.';
  String get orgProfilePhoneNew =>
      isArabic ? 'رقم هاتف جديد' : 'New phone number';
  String orgProfilePhoneCurrent(String masked) => isArabic
      ? 'الرقم الحالي: $masked — اتركه فارغاً لو مش هتغيّره'
      : 'Current: $masked — leave empty to keep it';

  String get orgProfileLocationSection =>
      isArabic ? 'العنوان والموقع' : 'Address & location';
  String get orgProfileLocationSaved =>
      isArabic ? 'تم حفظ الموقع على الخريطة' : 'Map location saved';

  String get orgProfileBankSection =>
      isArabic ? 'بيانات التبرع' : 'Donation details';
  String get orgProfileBankNote => isArabic
      ? 'أي تعديل هنا يتحدّث تلقائياً في كل الحالات المنشورة للمتبرعين.'
      : 'Changes here update every case published to donors.';

  String get orgProfileReviewNote => isArabic
      ? 'حالة الاعتماد يحددها مسؤول التطبيق ولا تتغير بالتعديل.'
      : 'Approval status is set by the app admin and is not changed by edits.';

  String orgProfileError(String? code) => switch (code) {
    'profile_load_failed' =>
      isArabic
          ? 'تعذّر تحميل بيانات الجمعية.'
          : 'Could not load the charity details.',
    'profile_save_failed' =>
      isArabic
          ? 'تعذّر حفظ التعديلات. حاول مجدداً.'
          : 'Could not save the changes. Try again.',
    _ => authError(code),
  };
}
