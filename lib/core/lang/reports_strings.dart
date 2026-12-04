import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/features/reports/data/models/report_period.dart';

/// Bilingual copy for the charity reports screen.
extension ReportsStringsX on AppStrings {
  String get reportsTitle => isArabic ? 'التقارير' : 'Reports';
  String reportsSubtitle(int count) => isArabic
      ? 'ملخص مجمّع من $count حالة — بدون أي بيانات تعرّف الأسر'
      : 'Aggregated from $count cases — nothing that identifies a family';
  String reportsPeriod(ReportPeriod period) => switch (period) {
    ReportPeriod.month => isArabic ? 'آخر 30 يوم' : 'Last 30 days',
    ReportPeriod.quarter => isArabic ? 'آخر 3 شهور' : 'Last 3 months',
    ReportPeriod.year => isArabic ? 'آخر سنة' : 'Last year',
    ReportPeriod.all => isArabic ? 'كل الفترات' : 'All time',
  };
  String get reportsCases => isArabic ? 'حالات مسجلة' : 'Cases registered';
  String get reportsIndividuals => isArabic ? 'فرد مستفيد' : 'People covered';
  String get reportsUrgentCases =>
      isArabic ? 'حالات بها احتياج عاجل' : 'Cases with urgent needs';
  String get reportsAverageFamily =>
      isArabic ? 'متوسط حجم الأسرة' : 'Average family size';
  String get reportsTrend =>
      isArabic ? 'الحالات المسجلة شهرياً' : 'Cases registered per month';
  String get reportsTrendNote => isArabic
      ? 'آخر 6 شهور، بغض النظر عن الفترة'
      : 'Last 6 months, any period';
  String get reportsByStatus => isArabic ? 'حسب حالة الملف' : 'By case status';
  String get reportsByClassification =>
      isArabic ? 'حسب التصنيف' : 'By classification';
  String get reportsByGovernorate =>
      isArabic ? 'التوزيع الجغرافي' : 'By governorate';
  String get reportsNeeds =>
      isArabic ? 'الاحتياجات المطلوبة' : 'Needs requested';
  String reportsUrgentOf(int count) =>
      isArabic ? '$count عاجل' : '$count urgent';
  String get reportsEstimatedCost =>
      isArabic ? 'التكلفة التقديرية للاحتياجات' : 'Estimated cost of needs';
  String get reportsFamilies => isArabic ? 'تكوين الأسر' : 'Household make-up';
  String get reportsChildren => isArabic ? 'أطفال' : 'Children';
  String get reportsElderly => isArabic ? 'كبار سن' : 'Elderly';
  String get reportsDisabled => isArabic ? 'ذوو إعاقة' : 'With disability';
  String get reportsStudents => isArabic ? 'طلاب' : 'Students';
  String get reportsFinance =>
      isArabic ? 'الوضع المالي للأسر' : 'Household finances';
  String get reportsAverageIncome =>
      isArabic ? 'متوسط الدخل' : 'Average income';
  String get reportsAverageExpenses =>
      isArabic ? 'متوسط المصروفات' : 'Average expenses';
  String get reportsAverageGap =>
      isArabic ? 'متوسط العجز/الفائض' : 'Average gap';
  String get reportsDebtShare =>
      isArabic ? 'أسر عليها ديون' : 'Families in debt';
  String get reportsNoBreadwinnerShare =>
      isArabic ? 'أسر بلا عائل' : 'Families without a breadwinner';
  String get reportsHealthShare =>
      isArabic ? 'أسر بها مشاكل صحية' : 'Families with health issues';
  String get reportsEmpty => isArabic
      ? 'لا توجد حالات مسجلة في هذه الفترة.'
      : 'No cases were registered in this period.';
  String get reportsNoCasesYet => isArabic
      ? 'لا توجد حالات بعد. التقارير تظهر بعد إضافة أول حالة.'
      : 'No cases yet. Reports appear after the first case is added.';
  String reportsTruncated(int count) => isArabic
      ? 'التقرير مبني على أحدث $count حالة فقط.'
      : 'This report covers the newest $count cases only.';
  String get reportsUnknown => isArabic ? 'غير محدد' : 'Not set';

  // Excel export.
  String get reportsExport => isArabic ? 'تصدير Excel' : 'Export to Excel';
  String get reportsExportFailed => isArabic
      ? 'تعذّر تجهيز ملف التقرير. حاول مجدداً.'
      : 'Could not build the report file. Try again.';
  String get reportsExportReady =>
      isArabic ? 'ملف التقرير جاهز للمشاركة' : 'The report file is ready';
  String get reportsSheetSummary => isArabic ? 'ملخص' : 'Summary';
  String get reportsSheetCases => isArabic ? 'الحالات' : 'Cases';
  String get reportsSheetNeeds => isArabic ? 'الاحتياجات' : 'Needs';
  String reportsExportTitle(String period) =>
      isArabic ? 'تقرير الجمعية — $period' : 'Charity report — $period';
  String reportsExportGenerated(String date) =>
      isArabic ? 'تاريخ الإصدار: $date' : 'Generated: $date';
  String get reportsExportPrivacy => isArabic
      ? 'لا يحتوي الملف على أسماء أو أرقام قومية أو أرقام هواتف.'
      : 'No names, national IDs or phone numbers are included.';
  String get reportsColItem => isArabic ? 'البند' : 'Item';
  String get reportsColValue => isArabic ? 'القيمة' : 'Value';
  String get reportsColCount => isArabic ? 'العدد' : 'Count';
  String get reportsColUrgent => isArabic ? 'عاجل' : 'Urgent';
  String get reportsColCaseCode => isArabic ? 'كود الحالة' : 'Case code';
  String get reportsColStatus => isArabic ? 'حالة الملف' : 'Status';
  String get reportsColGovernorate => isArabic ? 'المحافظة' : 'Governorate';
  String get reportsColArea => isArabic ? 'المنطقة' : 'Area';
  String get reportsColFamily => isArabic ? 'عدد الأفراد' : 'Family size';
  String get reportsColClassification =>
      isArabic ? 'التصنيف' : 'Classification';
  String get reportsColNeeds => isArabic ? 'الاحتياجات' : 'Needs';
  String get reportsColUrgentNeeds =>
      isArabic ? 'احتياجات عاجلة' : 'Urgent needs';
  String get reportsColCost =>
      isArabic ? 'التكلفة التقديرية' : 'Estimated cost';
  String get reportsColCreated => isArabic ? 'تاريخ التسجيل' : 'Registered on';
}
