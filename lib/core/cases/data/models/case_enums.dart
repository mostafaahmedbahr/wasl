/// Closed lists used by the household-case form.
///
/// Each enum keeps a stable backend value and a bilingual label so the same
/// vocabulary is used by the form, the review step and the stored document.
library;

import 'package:wasl/core/utils/backend_enum.dart';

enum MaritalStatus implements BackendEnum {
  single('single', 'أعزب', 'Single'),
  married('married', 'متزوج', 'Married'),
  divorced('divorced', 'مطلق', 'Divorced'),
  widowed('widowed', 'أرمل', 'Widowed');

  const MaritalStatus(this.backendValue, this.ar, this.en);

  @override
  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum HousingType implements BackendEnum {
  owned('owned', 'ملك', 'Owned'),
  rented('rented', 'إيجار', 'Rented'),
  hosted('hosted', 'استضافة', 'Hosted'),
  other('other', 'غير ذلك', 'Other');

  const HousingType(this.backendValue, this.ar, this.en);

  @override
  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum CaseClassification implements BackendEnum {
  poor('poor', 'فقيرة', 'Poor'),
  mostNeedy('most_needy', 'أشد احتياجًا', 'Most in need'),
  middle('middle', 'متوسطة', 'Middle income'),
  emergency('emergency', 'طارئة', 'Emergency');

  const CaseClassification(this.backendValue, this.ar, this.en);

  @override
  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum NeedPriority implements BackendEnum {
  urgent('urgent', 'عاجل', 'Urgent'),
  medium('medium', 'متوسط', 'Medium'),
  normal('normal', 'عادي', 'Normal');

  const NeedPriority(this.backendValue, this.ar, this.en);

  @override
  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum NeedUnit implements BackendEnum {
  piece('piece', 'قطعة', 'Piece'),
  kilo('kilo', 'كيلو', 'Kilogram'),
  month('month', 'شهر', 'Month'),
  money('money', 'مبلغ مالي', 'Money'),
  other('other', 'أخرى', 'Other');

  const NeedUnit(this.backendValue, this.ar, this.en);

  @override
  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum MemberRelation implements BackendEnum {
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

  @override
  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum EducationStatus implements BackendEnum {
  illiterate('illiterate', 'أمي', 'Illiterate'),
  primary('primary', 'ابتدائي', 'Primary'),
  preparatory('preparatory', 'إعدادي', 'Preparatory'),
  secondary('secondary', 'ثانوي', 'Secondary'),
  university('university', 'جامعي', 'University'),
  postgraduate('postgraduate', 'دراسات عليا', 'Postgraduate'),
  other('other', 'أخرى', 'Other');

  const EducationStatus(this.backendValue, this.ar, this.en);

  @override
  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

enum EmploymentStatus implements BackendEnum {
  employed('employed', 'يعمل', 'Employed'),
  unemployed('unemployed', 'لا يعمل', 'Unemployed'),
  student('student', 'طالب', 'Student'),
  retired('retired', 'متقاعد', 'Retired'),
  unable('unable', 'غير قادر', 'Unable to work'),
  other('other', 'أخرى', 'Other');

  const EmploymentStatus(this.backendValue, this.ar, this.en);

  @override
  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

/// Lifecycle of a household case.
///
/// ```text
/// new ─▶ underReview ─┬▶ accepted ─▶ approved ─▶ completed ─▶ archived
///  │        ▲   │     ├▶ needsCompletion ─▶ underReview
///  │        │   │     └▶ rejected ─▶ archived
///  └────────┴───┴──▶ rejected / archived
/// ```
/// `accepted` = the reviewer confirmed eligibility; `approved` = the org
/// admin approved aid for it. Every change is recorded as a
/// `CaseStatusChange`; jumping outside [allowedNext] is rejected.
enum CaseStatus implements BackendEnum {
  newCase('new', 'جديدة', 'New'),
  underReview('under_review', 'تحت المراجعة', 'Under review'),
  needsCompletion('needs_completion', 'تحتاج استكمال', 'Needs completion'),
  accepted('accepted', 'مقبولة', 'Accepted'),
  rejected('rejected', 'مرفوضة', 'Rejected'),
  approved('approved', 'معتمدة', 'Approved'),
  completed('completed', 'مكتملة', 'Completed'),
  archived('archived', 'مؤرشفة', 'Archived');

  const CaseStatus(this.backendValue, this.ar, this.en);

  @override
  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;

  static CaseStatus fromBackend(Object? value) =>
      enumFromBackend(values, value, fallback: CaseStatus.newCase);

  Set<CaseStatus> get allowedNext => switch (this) {
    CaseStatus.newCase => const {
      CaseStatus.underReview,
      CaseStatus.rejected,
      CaseStatus.archived,
    },
    CaseStatus.underReview => const {
      CaseStatus.needsCompletion,
      CaseStatus.accepted,
      CaseStatus.rejected,
    },
    CaseStatus.needsCompletion => const {
      CaseStatus.underReview,
      CaseStatus.archived,
    },
    CaseStatus.accepted => const {CaseStatus.approved, CaseStatus.rejected},
    CaseStatus.approved => const {CaseStatus.completed, CaseStatus.archived},
    CaseStatus.rejected => const {CaseStatus.archived},
    CaseStatus.completed => const {CaseStatus.archived},
    CaseStatus.archived => const <CaseStatus>{},
  };

  bool canTransitionTo(CaseStatus next) => allowedNext.contains(next);

  bool get isFinal => this == CaseStatus.archived;

  /// Completed, rejected or archived: the case is closed and its public copy
  /// is closed with it (HH-9).
  bool get isClosed =>
      this == CaseStatus.completed ||
      this == CaseStatus.rejected ||
      this == CaseStatus.archived;

  /// Moving to this status needs a written reason (HH-8).
  bool get needsReason =>
      this == CaseStatus.rejected ||
      this == CaseStatus.archived ||
      this == CaseStatus.needsCompletion;

  static const int reasonMin = 3;
  static const int reasonMax = 300;
}

/// Aid / need categories. Values match `RegistrationCatalog.aidTypes` ids
/// (legacy `rent` maps to [housing]).
enum NeedType implements BackendEnum {
  financial('financial', 'مالية', 'Financial'),
  food('food', 'غذائية', 'Food'),
  medical('medical', 'علاج وأدوية', 'Medical'),
  education('education', 'تعليم', 'Education'),
  housing('housing', 'إيجار وسكن', 'Rent and housing'),
  appliances('appliances', 'أجهزة منزلية', 'Home appliances'),
  clothing('clothing', 'ملابس', 'Clothing'),
  emergency('emergency', 'طارئة', 'Emergency'),
  other('other', 'أخرى', 'Other');

  const NeedType(this.backendValue, this.ar, this.en);

  @override
  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;

  static NeedType fromBackend(Object? value) => enumFromBackend(
    values,
    value,
    fallback: NeedType.other,
    aliases: const {'rent': NeedType.housing},
  );
}

/// How an aid record reached the household.
enum DeliveryMethod implements BackendEnum {
  inPerson('in_person', 'تسليم يدوي', 'In person'),
  homeDelivery('home_delivery', 'توصيل للمنزل', 'Home delivery'),
  bankTransfer('bank_transfer', 'تحويل بنكي', 'Bank transfer'),
  mobileWallet('mobile_wallet', 'محفظة إلكترونية', 'Mobile wallet'),
  voucher('voucher', 'قسيمة', 'Voucher'),
  other('other', 'أخرى', 'Other');

  const DeliveryMethod(this.backendValue, this.ar, this.en);

  @override
  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;

  static DeliveryMethod fromBackend(Object? value) =>
      enumFromBackend(values, value, fallback: DeliveryMethod.other);
}
