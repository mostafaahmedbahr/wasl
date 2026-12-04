import 'package:wasl/features/reports/data/models/report_workbook.dart';

/// Turns a [ReportWorkbook] into a file and hands it to the system share
/// sheet (save to files, WhatsApp, email, ...).
abstract interface class ReportExportRepository {
  /// Throws `ExportFailure('export_failed')`.
  Future<void> exportAndShare(ReportWorkbook workbook);
}
