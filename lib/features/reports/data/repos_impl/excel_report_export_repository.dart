import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/reports/data/models/report_workbook.dart';
import 'package:wasl/features/reports/data/repos/report_export_repository.dart';

/// Writes an `.xlsx` into the app's temporary folder and shares it. Nothing
/// leaves the device unless the user picks a destination.
class ExcelReportExportRepository implements ReportExportRepository {
  const ExcelReportExportRepository();

  static const String _mimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

  @override
  Future<void> exportAndShare(ReportWorkbook workbook) async {
    try {
      final bytes = encode(workbook);
      final folder = await getTemporaryDirectory();
      final file = File('${folder.path}/${workbook.fileName}');
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: _mimeType)],
          subject: workbook.title,
          title: workbook.title,
        ),
      );
    } catch (error) {
      if (kDebugMode) debugPrint('reports.export: $error');
      throw const ExportFailure('export_failed');
    }
  }

  /// The workbook as `.xlsx` bytes (exposed for tests).
  @visibleForTesting
  static List<int> encode(ReportWorkbook workbook) {
    final excel = Excel.createExcel();
    final placeholder = excel.getDefaultSheet();
    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#E3EFE5'),
    );

    for (final data in workbook.sheets) {
      final sheet = excel[data.name];
      sheet.isRTL = workbook.rightToLeft;
      for (final row in data.rows) {
        sheet.appendRow([for (final cell in row) _cell(cell)]);
      }
      // A table header is the first row, or a row right after a blank one.
      for (var r = 0; r < data.rows.length; r++) {
        final row = data.rows[r];
        final startsTable =
            r == 0 || data.rows[r - 1].every((cell) => cell == null);
        if (!startsTable || row.every((cell) => cell == null)) continue;
        for (var c = 0; c < row.length; c++) {
          sheet
                  .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r))
                  .cellStyle =
              headerStyle;
        }
      }
      final columns = data.rows.fold<int>(
        0,
        (max, row) => row.length > max ? row.length : max,
      );
      for (var c = 0; c < columns; c++) {
        sheet.setColumnWidth(c, c == 0 ? 34 : 18);
      }
    }

    if (placeholder != null &&
        !workbook.sheets.any((sheet) => sheet.name == placeholder)) {
      excel.delete(placeholder);
    }
    if (workbook.sheets.isNotEmpty) {
      excel.setDefaultSheet(workbook.sheets.first.name);
    }
    final bytes = excel.encode();
    if (bytes == null) throw const ExportFailure('export_failed');
    return bytes;
  }

  static CellValue? _cell(Object? value) => switch (value) {
    null => null,
    final int v => IntCellValue(v),
    final double v => DoubleCellValue(v),
    _ => TextCellValue('$value'),
  };
}
