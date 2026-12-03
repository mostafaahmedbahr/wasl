/// Closed lists used by the household-case form.
///
/// Each enum keeps a stable backend value and a bilingual label so the same
/// vocabulary is used by the form, the review step and the stored document.
library;

enum MaritalStatus {
  single('single', 'أعزب', 'Single'),
  married('married', 'متزوج', 'Married'),
  divorced('divorced', 'مطلق', 'Divorced'),
  widowed('widowed', 'أرمل', 'Widowed');

  const MaritalStatus(this.backendValue, this.ar, this.en);

  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum HousingType {
  owned('owned', 'ملك', 'Owned'),
  rented('rented', 'إيجار', 'Rented'),
  hosted('hosted', 'استضافة', 'Hosted'),
  other('other', 'غير ذلك', 'Other');

  const HousingType(this.backendValue, this.ar, this.en);

  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum CaseClassification {
  poor('poor', 'فقيرة', 'Poor'),
  mostNeedy('most_needy', 'أشد احتياجًا', 'Most in need'),
  middle('middle', 'متوسطة', 'Middle income'),
  emergency('emergency', 'طارئة', 'Emergency');

  const CaseClassification(this.backendValue, this.ar, this.en);

  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum NeedPriority {
  urgent('urgent', 'عاجل', 'Urgent'),
  medium('medium', 'متوسط', 'Medium'),
  normal('normal', 'عادي', 'Normal');

  const NeedPriority(this.backendValue, this.ar, this.en);

  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum NeedUnit {
  piece('piece', 'قطعة', 'Piece'),
  kilo('kilo', 'كيلو', 'Kilogram'),
  month('month', 'شهر', 'Month'),
  money('money', 'مبلغ مالي', 'Money'),
  other('other', 'أخرى', 'Other');

  const NeedUnit(this.backendValue, this.ar, this.en);

  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum MemberRelation {
  father('father', 'الأب', 'Father'),
  mother('mother', 'الأم', 'Mother'),
  spouse('spouse', 'الزوج/الزوجة', 'Spouse'),
  son('son', 'الابن', 'Son'),
  daughter('daughter', 'الابنة', 'Daughter'),
  brother('brother', 'الأخ', 'Brother'),
  sister('sister', 'الأخت', 'Sister'),
  grandfather('grandfather', 'الجد', 'Grandfather'),
  grandmother('grandmother', 'الجدة', 'Grandmother'),
  other('other', 'أخرى', 'Other');

  const MemberRelation(this.backendValue, this.ar, this.en);

  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum EducationStatus {
  illiterate('illiterate', 'أمي', 'Illiterate'),
  primary('primary', 'ابتدائي', 'Primary'),
  preparatory('preparatory', 'إعدادي', 'Preparatory'),
  secondary('secondary', 'ثانوي', 'Secondary'),
  university('university', 'جامعي', 'University'),
  postgraduate('postgraduate', 'دراسات عليا', 'Postgraduate'),
  other('other', 'أخرى', 'Other');

  const EducationStatus(this.backendValue, this.ar, this.en);

  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum EmploymentStatus {
  employed('employed', 'يعمل', 'Employed'),
  unemployed('unemployed', 'لا يعمل', 'Unemployed'),
  student('student', 'طالب', 'Student'),
  retired('retired', 'متقاعد', 'Retired'),
  unable('unable', 'غير قادر', 'Unable to work'),
  other('other', 'أخرى', 'Other');

  const EmploymentStatus(this.backendValue, this.ar, this.en);

  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum CaseStatus {
  newCase('new', 'جديد', 'New'),
  underReview('under_review', 'تحت المراجعة', 'Under review'),
  accepted('accepted', 'مقبول', 'Accepted'),
  rejected('rejected', 'مرفوض', 'Rejected'),
  completed('completed', 'مكتمل', 'Completed');

  const CaseStatus(this.backendValue, this.ar, this.en);

  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}
