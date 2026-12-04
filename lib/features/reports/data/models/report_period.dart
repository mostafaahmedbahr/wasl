/// Time window a report covers, counted back from today.
enum ReportPeriod {
  month,
  quarter,
  year,
  all;

  /// First moment inside the window, or `null` for [all].
  DateTime? startFrom(DateTime now) => switch (this) {
    ReportPeriod.month => DateTime(now.year, now.month, now.day - 30),
    ReportPeriod.quarter => DateTime(now.year, now.month, now.day - 90),
    ReportPeriod.year => DateTime(now.year - 1, now.month, now.day),
    ReportPeriod.all => null,
  };
}
