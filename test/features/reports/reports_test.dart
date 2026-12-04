import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/services/org_cases_store.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/reports/data/models/case_report.dart';
import 'package:wasl/features/reports/data/models/report_period.dart';
import 'package:wasl/features/reports/data/models/report_workbook.dart';
import 'package:wasl/features/reports/data/repos/report_export_repository.dart';
import 'package:wasl/features/reports/presentation/views/reports_view.dart';

import '../../support/auth_test_harness.dart';
import '../cases/cases_test_support.dart';

final _now = DateTime(2026, 12, 4);

class _FakeExporter implements ReportExportRepository {
  ReportWorkbook? last;
  bool fail = false;

  @override
  Future<void> exportAndShare(ReportWorkbook workbook) async {
    if (fail) throw const ExportFailure('export_failed');
    last = workbook;
  }
}

OrgCasesStore _store(List<HouseholdCase> cases) =>
    OrgCasesStore(FakeOrgCasesRepository(cases: cases));

/// sampleCases (Dec 1, Nov 28, Nov 20) plus one in October with no needs.
List<HouseholdCase> _cases() => [
  ...sampleCases(),
  householdCase(
    id: 'h4',
    code: 'CASE-00004',
    status: 'rejected',
    createdAt: '2026-10-05T10:00:00.000',
    extra: {
      'needs': <Object>[],
      'address': {'governorate': 'giza', 'area': '', 'housingType': 'owned'},
    },
  ),
];

Future<void> _pump(WidgetTester tester, Widget view) async {
  tester.view.physicalSize = const Size(390 * 3, 2600 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await pumpAuthApp(tester, Scaffold(body: view));
}

void main() {
  group('CaseReport', () {
    test('aggregates the cases inside the period', () {
      final report = CaseReport.build(
        _cases(),
        period: ReportPeriod.month,
        now: _now,
      );

      // h4 (October) is outside the last 30 days.
      expect(report.totalCases, 3);
      expect(report.allTimeCases, 4);
      expect(report.statusCounts, {
        CaseStatus.newCase: 1,
        CaseStatus.underReview: 1,
        CaseStatus.approved: 1,
      });
      expect(report.individuals, 12);
      expect(report.children, 6);
      expect(report.urgentCases, 3);
      expect(report.needCounts[NeedType.medical]!.urgent, 3);
      expect(report.averageGap, -1500);
      expect(report.debtShare, 1);
      expect(report.governorateCounts, {'cairo': 3});
    });

    test('all time includes every case; the trend is six months', () {
      final report = CaseReport.build(
        _cases(),
        period: ReportPeriod.all,
        now: _now,
      );

      expect(report.totalCases, 4);
      expect(report.governorateCounts.keys.first, 'cairo');
      expect(report.urgentCases, 3);
      expect(report.monthlyTrend.map((p) => p.$1.month), [7, 8, 9, 10, 11, 12]);
      expect(report.monthlyTrend.map((p) => p.$2), [0, 0, 0, 1, 2, 1]);
    });

    test('an empty period reports zeros without dividing by zero', () {
      final report = CaseReport.build(
        const [],
        period: ReportPeriod.quarter,
        now: _now,
      );
      expect(report.isEmpty, isTrue);
      expect(report.averageFamilySize, 0);
      expect(report.averageIncome, 0);
    });
  });

  group('ReportsView', () {
    testWidgets('shows headline figures and switches period', (tester) async {
      await _pump(
        tester,
        ReportsView(
          store: _store(_cases()),
          exporter: _FakeExporter(),
          clock: () => _now,
        ),
      );

      // Default period: last 3 months → all four cases.
      expect(find.text('آخر 3 شهور'), findsOneWidget);
      expect(find.text('حالات مسجلة'), findsOneWidget);
      expect(find.text('16'), findsWidgets); // individuals
      expect(find.text('الجيزة'), findsOneWidget);
      // No names, codes or phones on a report.
      expect(find.textContaining('محمود'), findsNothing);
      expect(find.textContaining('CASE-'), findsNothing);

      await tester.tap(find.text('آخر 30 يوم'));
      await tester.pumpAndSettle();
      expect(find.text('الجيزة'), findsNothing);
      expect(find.text('12'), findsWidgets);
    });

    testWidgets('a period with no cases says so', (tester) async {
      await _pump(
        tester,
        ReportsView(
          exporter: _FakeExporter(),
          store: _store([
            householdCase(createdAt: '2025-01-01T10:00:00.000'),
          ]),
          clock: () => _now,
        ),
      );
      expect(find.text('لا توجد حالات مسجلة في هذه الفترة.'), findsOneWidget);

      await tester.tap(find.text('كل الفترات'));
      await tester.pumpAndSettle();
      expect(find.text('لا توجد حالات مسجلة في هذه الفترة.'), findsNothing);
    });

    testWidgets('no cases at all, then a failure with retry', (tester) async {
      final repository = FakeOrgCasesRepository(
        cases: const [],
        error: const CaseFailure('permission_denied'),
      );
      await _pump(
        tester,
        ReportsView(
          store: OrgCasesStore(repository),
          exporter: _FakeExporter(),
          clock: () => _now,
        ),
      );
      expect(find.textContaining('لا تملك صلاحية'), findsOneWidget);

      repository.error = null;
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('التقارير تظهر بعد إضافة أول حالة'),
        findsOneWidget,
      );
    });

    testWidgets('a new case reloads the report', (tester) async {
      final repository = FakeOrgCasesRepository(cases: const []);
      final changes = StreamController<String>.broadcast();
      addTearDown(changes.close);
      await _pump(
        tester,
        ReportsView(
          store: OrgCasesStore(repository, changes: changes.stream),
          exporter: _FakeExporter(),
          clock: () => _now,
        ),
      );

      repository.cases = _cases();
      changes.add('h1');
      await tester.pumpAndSettle();
      expect(find.text('حالات مسجلة'), findsOneWidget);
    });
  });
}
