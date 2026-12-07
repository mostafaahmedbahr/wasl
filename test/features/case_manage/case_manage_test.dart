import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/notifications/data/services/case_completion_push.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/cases/data/models/aid_record.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/add_new_case/data/models/case_draft.dart';
import 'package:wasl/features/add_new_case/data/repos/add_new_case_repository.dart';
import 'package:wasl/features/add_new_case/presentation/views/edit_case_view.dart';
import 'package:wasl/features/aid_records/data/models/aid_record_draft.dart';
import 'package:wasl/features/aid_records/data/repos/aid_records_repository.dart';
import 'package:wasl/features/aid_records/presentation/widgets/aid_records_section.dart';
import 'package:wasl/features/case_details/data/models/case_donations_summary.dart';
import 'package:wasl/features/case_details/presentation/views/case_details_view.dart';

import '../../support/auth_test_harness.dart';
import '../cases/cases_test_support.dart';

Future<void> _tall(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390 * 3, 3200 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// A screen with one button that pushes [route]; [onResult] gets what it
/// popped.
Widget _launcher(Route<bool> Function() route, void Function(bool?) onResult) {
  return Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () async =>
              onResult(await Navigator.of(context).push(route())),
          child: const Text('open'),
        ),
      ),
    ),
  );
}

class FakeEditRepository implements AddNewCaseRepository {
  FakeEditRepository({this.error});

  final CaseFailure? error;
  CaseDraft? lastDraft;
  HouseholdCase? lastOriginal;

  @override
  Future<List<CaseDuplicate>> findDuplicates(String nationalId) async =>
      const [];

  @override
  Future<CreatedCase> createCase(CaseDraft draft) async =>
      throw UnimplementedError();

  @override
  Future<void> updateCase(HouseholdCase original, CaseDraft draft) async {
    if (error != null) throw error!;
    lastOriginal = original;
    lastDraft = draft;
  }
}

class FakeAidRepository implements AidRecordsRepository {
  FakeAidRepository(this.records);

  List<AidRecord> records;
  AidRecordDraft? lastDraft;

  @override
  Future<List<AidRecord>> recordsFor(HouseholdCase householdCase) async =>
      records;

  @override
  Future<AidRecord> add(
    HouseholdCase householdCase,
    AidRecordDraft draft,
  ) async {
    lastDraft = draft;
    final record = AidRecord(
      id: 'a${records.length + 1}',
      caseId: householdCase.id,
      orgId: householdCase.ownerOrgId,
      type: draft.type,
      value: draft.value,
      quantity: draft.quantity,
      date: draft.date,
      deliveredByUid: 'charity-1',
      deliveredByName: 'سارة',
      deliveryMethod: draft.deliveryMethod,
      notes: draft.notes.isEmpty ? null : draft.notes,
      supersedes: draft.supersedes?.id,
    );
    records = [...records, record];
    return record;
  }
}

AidRecord _aid(String id, double value, {String? supersedes, int day = 1}) =>
    AidRecord(
      id: id,
      caseId: 'h1',
      orgId: 'charity-1',
      type: NeedType.food,
      value: value,
      date: DateTime(2026, 11, day),
      deliveredByUid: 'charity-1',
      deliveredByName: 'سارة',
      deliveryMethod: DeliveryMethod.inPerson,
      supersedes: supersedes,
    );

void main() {
  group('status', () {
    testWidgets('owner rejects a case with a reason; publish disappears', (
      tester,
    ) async {
      await _tall(tester);
      final item = householdCase(status: 'under_review');
      final repository = FakeCaseDetailsRepository(byId: {'h1': item});
      await pumpAuthApp(
        tester,
        CaseDetailsView(caseId: 'h1', repository: repository, canManage: true),
      );
      expect(find.byKey(const ValueKey('case-publish')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('case-status')));
      await tester.pumpAndSettle();
      // Only the steps the state machine allows from under_review.
      expect(find.byKey(const ValueKey('status-accepted')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('status-needs_completion')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('status-completed')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('status-rejected')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('case-status-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('اكتب سبب من 3 لـ 300 حرف'), findsOneWidget);
      expect(repository.lastStatus, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('case-status-reason')),
        'الدخل كافي',
      );
      await tester.tap(find.byKey(const ValueKey('case-status-confirm')));
      await tester.pumpAndSettle();

      expect(repository.lastStatus, CaseStatus.rejected);
      expect(repository.lastReason, 'الدخل كافي');
      expect(find.text('الحالة بقت «مرفوضة».'), findsOneWidget);
      expect(find.byKey(const ValueKey('case-publish')), findsNothing);
    });

    testWidgets('a stale case says so', (tester) async {
      await _tall(tester);
      final repository = FakeCaseDetailsRepository(
        byId: {'h1': householdCase()},
        statusError: const CaseFailure('case_changed'),
      );
      await pumpAuthApp(
        tester,
        CaseDetailsView(caseId: 'h1', repository: repository, canManage: true),
      );
      await tester.tap(find.byKey(const ValueKey('case-status')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('status-under_review')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('case-status-confirm')));
      await tester.pumpAndSettle();

      expect(
        find.text('الحالة اتعدّلت من مكان تاني. حدّث الصفحة وحاول تاني.'),
        findsOneWidget,
      );
    });

    testWidgets('a funded case nudges the charity to close it', (tester) async {
      await _tall(tester);
      const publicCase = PublicCase(
        id: 'h1',
        ownerOrgId: 'charity-1',
        orgName: 'جمعية الخير',
        title: 'علاج ضغط لأب',
        story: 'أب يعمل باليومية ويحتاج علاج ضغط شهري.',
        category: NeedType.medical,
        governorate: 'cairo',
        area: 'nasr_city',
        requiredAmount: 3000,
        status: PublicCaseStatus.published,
      );
      final repository = FakeCaseDetailsRepository(
        byId: {'h1': householdCase(status: 'approved')},
        summary: const CaseDonationsSummary(
          publicCase: publicCase,
          funding: CaseFunding(collectedAmount: 3000, confirmedCount: 4),
        ),
      );
      await pumpAuthApp(
        tester,
        CaseDetailsView(caseId: 'h1', repository: repository, canManage: true),
      );

      expect(find.byKey(const ValueKey('case-funded-banner')), findsOneWidget);
      expect(find.text('تعديل النشر للمتبرعين'), findsOneWidget);

      // One tap from the banner marks the aid delivered (completed).
      await tester.tap(find.byKey(const ValueKey('case-mark-delivered')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('case-status-confirm')));
      await tester.pumpAndSettle();

      expect(repository.lastStatus, CaseStatus.completed);
      // …and pushes "aid delivered" to that case's donors.
      expect((sl<CaseCompletionPush>() as FakeCaseCompletionPush).notified, [
        'h1',
      ]);
    });

    testWidgets('the app admin only reads the case', (tester) async {
      await _tall(tester);
      await pumpAuthApp(
        tester,
        CaseDetailsView(
          caseId: 'h1',
          repository: FakeCaseDetailsRepository(byId: {'h1': householdCase()}),
        ),
      );
      expect(find.byKey(const ValueKey('case-edit')), findsNothing);
      expect(find.byKey(const ValueKey('case-status')), findsNothing);
      expect(find.text('سجل المساعدات'), findsNothing);
    });
  });

  group('edit', () {
    testWidgets('saves the edited fields and keeps what the form lacks', (
      tester,
    ) async {
      await _tall(tester);
      final item = householdCase(
        extra: {
          'needs': [
            {
              'typeId': 'medical',
              'description': 'علاج ضغط',
              'quantity': 1,
              'unit': 'month',
              'priority': 'urgent',
              'estimatedCost': 800,
            },
          ],
        },
      );
      final repository = FakeEditRepository();
      bool? result;
      await pumpAuthApp(
        tester,
        _launcher(
          () => EditCaseView.route(item, repository: repository),
          (value) => result = value,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // Identity is shown, not editable.
      expect(find.textContaining('••••4321'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('edit-case-phone')),
        '01112223334',
      );
      final save = find.byKey(const ValueKey('edit-case-save'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      final fields = repository.lastDraft!.editableFields();
      expect(fields['primaryPhone'], '01112223334');
      expect((fields['address'] as Map)['governorate'], 'cairo');
      expect((fields['address'] as Map)['rentAmount'], 1500);
      final needs = fields['needs'] as List;
      expect(needs.single['estimatedCost'], 800);
      expect(needs.single['priority'], 'urgent');
      expect(
        ((fields['family'] as Map)['members'] as List).single['name'],
        'سلمى',
      );
      expect(fields.containsKey('fullName'), isFalse);
      expect(fields.containsKey('nationalIdHash'), isFalse);
      expect(result, isTrue);
      expect(find.text('تم حفظ تعديلات الحالة.'), findsOneWidget);
    });

    testWidgets('a stale case is not overwritten', (tester) async {
      await _tall(tester);
      final repository = FakeEditRepository(
        error: const CaseFailure('case_changed'),
      );
      await pumpAuthApp(
        tester,
        EditCaseView(householdCase: householdCase(), repository: repository),
      );
      final save = find.byKey(const ValueKey('edit-case-save'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(
        find.text('الحالة اتعدّلت من مكان تاني. حدّث الصفحة وحاول تاني.'),
        findsOneWidget,
      );
    });
  });

  group('aid records', () {
    Future<FakeAidRepository> pumpSection(
      WidgetTester tester, {
      String status = 'approved',
    }) async {
      await _tall(tester);
      final repository = FakeAidRepository([
        _aid('a1', 500),
        _aid('a2', 450, supersedes: 'a1', day: 2),
      ]);
      await pumpAuthApp(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: AidRecordsSection(
              householdCase: householdCase(status: status),
              repository: repository,
              onOpenProof: (_, _) {},
            ),
          ),
        ),
      );
      return repository;
    }

    test('the total skips corrected records', () {
      final history = AidHistory([
        _aid('a1', 500),
        _aid('a2', 450, supersedes: 'a1', day: 2),
        _aid('a3', 100, day: 3),
      ]);
      expect(history.totalValue, 550);
      expect(history.records.first.id, 'a3');
      expect(history.isCorrected(history.records.last), isTrue);
    });

    testWidgets('lists records and marks the corrected one', (tester) async {
      await pumpSection(tester);

      expect(find.text('مُصحَّح'), findsOneWidget);
      expect(find.text('تصحيح لسجل سابق'), findsOneWidget);
      expect(find.textContaining('إجمالي المسلَّم: 450'), findsOneWidget);
      // A corrected record cannot be corrected again.
      expect(find.byKey(const ValueKey('aid-correct-a1')), findsNothing);
      expect(find.byKey(const ValueKey('aid-correct-a2')), findsOneWidget);
    });

    testWidgets('records aid; needs a value or a quantity', (tester) async {
      final repository = await pumpSection(tester);

      await tester.tap(find.byKey(const ValueKey('aid-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('aid-save')));
      await tester.pumpAndSettle();
      expect(find.text('اكتب القيمة أو الكمية'), findsOneWidget);
      expect(repository.lastDraft, isNull);

      await tester.enterText(find.byKey(const ValueKey('aid-value')), '300');
      await tester.enterText(
        find.byKey(const ValueKey('aid-notes')),
        'تم التسليم للأم',
      );
      await tester.tap(find.byKey(const ValueKey('aid-save')));
      await tester.pumpAndSettle();

      final draft = repository.lastDraft!;
      expect(draft.value, 300);
      expect(draft.quantity, isNull);
      // The case's urgent need is the default type.
      expect(draft.type, NeedType.medical);
      expect(draft.supersedes, isNull);
      expect(find.text('تم تسجيل المساعدة.'), findsOneWidget);
      expect(find.text('تم التسليم للأم'), findsOneWidget);
    });

    testWidgets('a correction points at the record it replaces', (
      tester,
    ) async {
      final repository = await pumpSection(tester);

      await tester.tap(find.byKey(const ValueKey('aid-correct-a2')));
      await tester.pumpAndSettle();
      expect(find.text('تصحيح سجل مساعدة'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('aid-value')), '400');
      await tester.tap(find.byKey(const ValueKey('aid-save')));
      await tester.pumpAndSettle();

      expect(repository.lastDraft!.supersedes!.id, 'a2');
      expect(repository.lastDraft!.value, 400);
      expect(find.textContaining('إجمالي المسلَّم: 400'), findsOneWidget);
    });

    testWidgets('an archived case takes no new records', (tester) async {
      await pumpSection(tester, status: 'archived');
      expect(find.byKey(const ValueKey('aid-add')), findsNothing);
      expect(find.byKey(const ValueKey('aid-correct-a2')), findsNothing);
    });
  });
}
