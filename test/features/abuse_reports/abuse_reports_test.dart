import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/abuse_reports/data/models/abuse_report.dart';
import 'package:wasl/features/abuse_reports/data/repos/abuse_reports_repository.dart';
import 'package:wasl/features/abuse_reports/presentation/views/abuse_report_sheet.dart';
import 'package:wasl/features/abuse_reports/presentation/views/admin_abuse_reports_view.dart';
import 'package:wasl/features/admin/data/models/admin_enums.dart';
import 'package:wasl/features/public_cases/data/repos/public_cases_repository.dart';
import 'package:wasl/features/public_cases/presentation/views/public_case_details_view.dart';

import '../../support/auth_test_harness.dart';
import '../admin/admin_test_support.dart';

/// In-memory [AbuseReportsRepository] that records what it is asked.
class FakeAbuseReportsRepository implements AbuseReportsRepository {
  FakeAbuseReportsRepository({List<AbuseReport>? reports})
    : reports = reports ?? [];

  List<AbuseReport> reports;
  final List<(String, AbuseReportDraft)> sent = [];
  final List<(String, AbuseReportStatus, String)> decisions = [];
  String? failNext;

  void _maybeFail() {
    final code = failNext;
    failNext = null;
    if (code != null) throw AbuseReportFailure(code);
  }

  @override
  Future<Map<AbuseReportTarget, AbuseReport>> myReports({
    required String caseId,
    required String orgId,
  }) async => {
    for (final report in reports)
      if (report.reporterUid == 'donor-1' &&
          report.targetId ==
              (report.target == AbuseReportTarget.charity ? orgId : caseId))
        report.target: report,
  };

  @override
  Future<AbuseReport> submit({
    required String caseId,
    required String reporterName,
    required AbuseReportDraft draft,
  }) async {
    _maybeFail();
    sent.add((reporterName, draft));
    final report = _report(
      id: 'r-${sent.length}',
      target: draft.target,
      reason: draft.reason,
      details: draft.details.trim(),
    );
    reports.add(report);
    return report;
  }

  @override
  Future<List<AbuseReport>> latest({int limit = 200}) async {
    _maybeFail();
    return reports;
  }

  @override
  Future<void> decide(
    String reportId,
    AbuseReportStatus decision,
    String note,
  ) async {
    _maybeFail();
    decisions.add((reportId, decision, note));
  }
}

AbuseReport _report({
  required String id,
  AbuseReportTarget target = AbuseReportTarget.publicCase,
  AbuseReportReason reason = AbuseReportReason.fraud,
  AbuseReportStatus status = AbuseReportStatus.open,
  String details = '',
  String reporterUid = 'donor-1',
}) => AbuseReport(
  id: id,
  reporterUid: reporterUid,
  reporterName: 'أحمد علي',
  target: target,
  targetId: target == AbuseReportTarget.charity ? 'charity-1' : 'c1',
  caseId: 'c1',
  caseTitle: 'أسرة تحتاج إيجار',
  orgId: 'charity-1',
  orgName: 'جمعية الخير',
  reason: reason,
  details: details,
  status: status,
  createdAt: DateTime(2026, 12, 10, 9),
);

const _donor = AppUser(
  uid: 'donor-1',
  email: 'ahmed@example.com',
  displayName: 'أحمد علي',
  accountType: AccountType.donor,
);

PublicCaseItem _caseItem() => const PublicCaseItem(
  publicCase: PublicCase(
    id: 'c1',
    ownerOrgId: 'charity-1',
    orgName: 'جمعية الخير',
    title: 'أسرة تحتاج إيجار',
    story: 'قصة',
    category: NeedType.housing,
    governorate: 'cairo',
    area: '',
    requiredAmount: 3000,
    status: PublicCaseStatus.published,
    payment: PublicCasePayment(
      bankName: 'بنك مصر',
      bankAccountNumber: '123',
      note: '',
    ),
  ),
);

class _OneCaseRepository implements PublicCasesRepository {
  @override
  Future<PublicCasesPage> publishedCases({
    Object? after,
    int limit = 30,
  }) async => PublicCasesPage(items: [_caseItem()]);

  @override
  Future<PublicCaseItem> caseById(String id) async => _caseItem();
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await pumpAuthApp(tester, child);
}

/// Lets the toast finish its timer so no timer outlives the test.
Future<void> _settleToast(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpAndSettle();
}

Future<void> _openSheet(
  WidgetTester tester,
  FakeAbuseReportsRepository repository,
) async {
  await _pump(
    tester,
    Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => showAbuseReportSheet(
            context,
            caseId: 'c1',
            orgId: 'charity-1',
            reporterName: 'أحمد علي',
            repository: repository,
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  group('model', () {
    test('one id per donor and target (REP-2)', () {
      expect(
        AbuseReport.idFor(
          reporterUid: 'u1',
          target: AbuseReportTarget.charity,
          targetId: 'org-9',
        ),
        'u1_charity_org-9',
      );
    });

    test('details: optional, required with "other", at most 500', () {
      expect(AbuseReport.detailsError(AbuseReportReason.fraud, ''), isNull);
      expect(
        AbuseReport.detailsError(AbuseReportReason.other, 'قصير'),
        'invalid_details',
      );
      expect(
        AbuseReport.detailsError(AbuseReportReason.other, 'تفاصيل كافية هنا'),
        isNull,
      );
      expect(
        AbuseReport.detailsError(AbuseReportReason.fraud, 'x' * 501),
        'invalid_details',
      );
    });

    test('reads stored values and falls back on unknown ones', () {
      final report = AbuseReport.fromMap('id', {
        'targetType': 'charity',
        'reason': 'fake_case',
        'status': 'dismissed',
        'resolutionNote': '  ',
      });
      expect(report.target, AbuseReportTarget.charity);
      expect(report.reason, AbuseReportReason.fakeCase);
      expect(report.status, AbuseReportStatus.dismissed);
      expect(report.resolutionNote, isNull);
      expect(
        AbuseReport.fromMap('id', {'reason': 'spam'}).reason,
        AbuseReportReason.other,
      );
    });
  });

  group('donor sheet', () {
    testWidgets('sends the target, reason and details', (tester) async {
      final repository = FakeAbuseReportsRepository();
      await _openSheet(tester, repository);

      expect(find.text('إبلاغ إدارة وصل'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('report-target-charity')));
      await tester.tap(find.byKey(const ValueKey('report-reason-fraud')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('report-details')),
        'بيطلبوا فلوس على رقم شخصي',
      );
      await tester.tap(find.byKey(const ValueKey('report-submit')));
      await tester.pumpAndSettle();

      expect(repository.sent, hasLength(1));
      final (name, draft) = repository.sent.single;
      expect(name, 'أحمد علي');
      expect(draft.target, AbuseReportTarget.charity);
      expect(draft.reason, AbuseReportReason.fraud);
      expect(draft.details, 'بيطلبوا فلوس على رقم شخصي');
      // The sheet closed with a confirmation.
      expect(find.text('إبلاغ إدارة وصل'), findsNothing);
      expect(find.text('وصل بلاغك وهيتراجع من إدارة وصل.'), findsOneWidget);
      await _settleToast(tester);
    });

    testWidgets('"other" needs details before sending', (tester) async {
      final repository = FakeAbuseReportsRepository();
      await _openSheet(tester, repository);

      await tester.tap(find.byKey(const ValueKey('report-reason-other')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('report-submit')));
      await tester.pumpAndSettle();

      expect(repository.sent, isEmpty);
      expect(find.textContaining('التفاصيل لازم تكون'), findsOneWidget);
    });

    testWidgets('a target already reported shows its status', (tester) async {
      final repository = FakeAbuseReportsRepository(
        reports: [_report(id: 'r1')],
      );
      await _openSheet(tester, repository);

      expect(find.byKey(const ValueKey('report-already-sent')), findsOneWidget);
      expect(find.byKey(const ValueKey('report-submit')), findsNothing);

      // The charity was not reported yet: the form is there.
      await tester.tap(find.byKey(const ValueKey('report-target-charity')));
      await tester.pump();
      expect(find.byKey(const ValueKey('report-submit')), findsOneWidget);
    });

    testWidgets('only donors see the report button on a case', (tester) async {
      await _pump(
        tester,
        PublicCaseDetailsView(
          key: const ValueKey('donor'),
          caseId: 'c1',
          user: _donor,
          repository: _OneCaseRepository(),
          reportsRepository: FakeAbuseReportsRepository(),
        ),
      );
      expect(find.byKey(const ValueKey('public-case-report')), findsOneWidget);

      await _pump(
        tester,
        PublicCaseDetailsView(
          key: const ValueKey('charity'),
          caseId: 'c1',
          user: const AppUser(
            uid: 'charity-1',
            email: 'c@example.com',
            displayName: 'جمعية',
            accountType: AccountType.charityOrg,
          ),
          repository: _OneCaseRepository(),
        ),
      );
      expect(find.byKey(const ValueKey('public-case-report')), findsNothing);
    });
  });

  group('admin reports', () {
    testWidgets('lists open reports and resolves one with a note', (
      tester,
    ) async {
      final repository = FakeAbuseReportsRepository(
        reports: [
          _report(id: 'r1', details: 'الأرقام مش مظبوطة'),
          _report(id: 'r2', status: AbuseReportStatus.dismissed),
        ],
      );
      await _pump(
        tester,
        AdminAbuseReportsView(
          repository: repository,
          adminRepository: FakeAdminRepository(),
        ),
      );

      expect(find.text('مفتوحة (1)'), findsOneWidget);
      expect(find.text('الأرقام مش مظبوطة'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('report-resolve-r1')));
      await tester.pumpAndSettle();
      // A note is required.
      await tester.tap(find.byKey(const ValueKey('report-decision-submit')));
      await tester.pumpAndSettle();
      expect(repository.decisions, isEmpty);

      await tester.enterText(
        find.byKey(const ValueKey('report-decision-note')),
        'تم التواصل مع الجمعية',
      );
      await tester.tap(find.byKey(const ValueKey('report-decision-submit')));
      await tester.pumpAndSettle();

      expect(repository.decisions, [
        ('r1', AbuseReportStatus.resolved, 'تم التواصل مع الجمعية'),
      ]);
      expect(find.text('مفتوحة (0)'), findsOneWidget);
      expect(find.text('تمت المعالجة (1)'), findsOneWidget);
      await _settleToast(tester);
    });

    testWidgets('suspends the reported charity after confirming', (
      tester,
    ) async {
      final admin = FakeAdminRepository();
      await _pump(
        tester,
        AdminAbuseReportsView(
          repository: FakeAbuseReportsRepository(reports: [_report(id: 'r1')]),
          adminRepository: admin,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('report-suspend-r1')));
      await tester.pumpAndSettle();
      expect(find.text('إيقاف الحساب؟'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'إيقاف'));
      await tester.pumpAndSettle();

      expect(admin.statusChanges, [('charity-1', AccountStatus.suspended)]);
      expect(find.byKey(const ValueKey('report-suspend-r1')), findsNothing);
      await _settleToast(tester);
    });

    testWidgets('a decision made elsewhere says so', (tester) async {
      final repository = FakeAbuseReportsRepository(
        reports: [_report(id: 'r1')],
      );
      await _pump(
        tester,
        AdminAbuseReportsView(
          repository: repository,
          adminRepository: FakeAdminRepository(),
        ),
      );

      repository.failNext = 'already_decided';
      await tester.tap(find.byKey(const ValueKey('report-dismiss-r1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('report-decision-note')),
        'مكرر',
      );
      await tester.tap(find.byKey(const ValueKey('report-decision-submit')));
      await tester.pumpAndSettle();

      expect(find.text('البلاغ ده اتاخد فيه قرار بالفعل.'), findsOneWidget);
      await _settleToast(tester);
    });
  });
}
