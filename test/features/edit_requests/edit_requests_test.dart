import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/edit_requests/data/repos/edit_requests_repository.dart';
import 'package:wasl/core/edit_requests/data/services/identity_lookup.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/edit_requests/presentation/view_model/states/edit_requests_state.dart';
import 'package:wasl/features/edit_requests/presentation/views/edit_request_form_view.dart';
import 'package:wasl/features/edit_requests/presentation/views/edit_requests_view.dart';

import '../../support/auth_test_harness.dart';

final _now = DateTime(2026, 12, 14, 12);

EditRequest _request(
  String id, {
  EditRequestStatus status = EditRequestStatus.newRequest,
  String decisionNote = '',
  DateTime? createdAt,
  String? parentRequestId,
}) => EditRequest(
  id: id,
  householdId: 'h-$id',
  caseCode: 'CASE-000$id',
  nationalIdHash: 'a' * 64,
  ownerOrgId: 'charity-1',
  requesterOrgId: 'charity-2',
  requesterOrgName: 'جمعية النور',
  requesterUid: 'charity-2',
  note: 'رقم التليفون الصحيح 01012345678',
  reason: 'الأسرة بلغتنا',
  status: status,
  decisionNote: decisionNote,
  parentRequestId: parentRequestId,
  createdAt: createdAt ?? _now.subtract(const Duration(hours: 2)),
);

class _FakeRepo implements EditRequestsRepository {
  _FakeRepo({
    this.incomingItems = const [],
    this.sentItems = const [],
    this.overdueItems = const [],
    this.decideError,
  });

  List<EditRequest> incomingItems;
  List<EditRequest> sentItems;
  List<EditRequest> overdueItems;
  final EditRequestFailure? decideError;

  final List<EditRequestDraft> submitted = [];
  final List<(String, EditRequestStatus, String, bool)> decisions = [];

  @override
  Future<void> submit(EditRequestDraft draft) async => submitted.add(draft);

  @override
  Future<List<EditRequest>> incoming() async => incomingItems;

  @override
  Future<List<EditRequest>> sent() async => sentItems;

  @override
  Future<List<EditRequest>> overdue() async => overdueItems;

  @override
  Future<EditRequest> decide(
    EditRequest request,
    EditRequestStatus status, {
    String note = '',
    bool asAdmin = false,
  }) async {
    if (decideError != null) throw decideError!;
    decisions.add((request.id, status, note, asAdmin));
    return request.decided(status, note: note, byAdmin: asAdmin, at: _now);
  }
}

Future<void> _pump(WidgetTester tester, Widget view) async {
  tester.view.physicalSize = const Size(390 * 3, 1600 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await pumpAuthApp(tester, view);
}

Future<void> _note(WidgetTester tester, String text) async {
  await tester.enterText(
    find.descendant(
      of: find.byKey(const ValueKey('edit-request-decision-note')),
      matching: find.byType(EditableText),
    ),
    text,
  );
  await tester.tap(find.byKey(const ValueKey('edit-request-decision-submit')));
  await tester.pumpAndSettle();
}

void main() {
  group('EditRequest', () {
    test('is overdue once pending past 72 hours', () {
      final fresh = _request('1');
      final old = _request(
        '2',
        createdAt: _now.subtract(const Duration(hours: 72)),
      );
      final decided = _request(
        '3',
        status: EditRequestStatus.rejected,
        createdAt: _now.subtract(const Duration(days: 9)),
      );
      expect(fresh.isOverdue(_now), isFalse);
      expect(old.isOverdue(_now), isTrue);
      expect(decided.isOverdue(_now), isFalse);
    });

    test('parses status and a resubmission links its parent', () {
      final parsed = EditRequest.fromMap('r1', {
        'householdId': 'h1',
        'caseCode': 'CASE-00001',
        'status': 'clarification',
        'decisionNote': ' ابعتوا الرقم كامل ',
      });
      expect(parsed.status, EditRequestStatus.clarification);
      expect(parsed.decisionNote, 'ابعتوا الرقم كامل');

      final next = EditRequestDraft.resubmit(
        parsed,
        note: 'الرقم 01012345678',
        reason: 'توضيح',
      );
      expect(next.parentRequestId, 'r1');
      expect(next.householdId, 'h1');
    });

    test('IdentityLookup reads every owner entry', () {
      final matches = IdentityLookup.parse({
        'owners': {
          'h1': {'ownerOrgId': 'charity-1', 'caseCode': 'CASE-00001'},
          'h2': {'ownerOrgId': 'charity-2', 'caseCode': 'CASE-00007'},
        },
      });
      expect(matches.map((m) => m.ownerOrgId), ['charity-1', 'charity-2']);
      expect(IdentityLookup.parse(null), isEmpty);
    });
  });

  group('EditRequestsView (charity)', () {
    testWidgets('owner rejects an incoming request with a note', (
      tester,
    ) async {
      final repo = _FakeRepo(incomingItems: [_request('1')]);
      await _pump(
        tester,
        EditRequestsView(repository: repo, clock: () => _now),
      );

      expect(find.text('واردة (1)'), findsOneWidget);
      expect(find.text('من: جمعية النور · 14/12/2026'), findsOneWidget);
      expect(find.text('رقم التليفون الصحيح 01012345678'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('edit-request-reject-1')));
      await tester.pumpAndSettle();

      // A note is required to reject.
      await _note(tester, '');
      expect(find.textContaining('اكتب من 3 إلى 300 حرف'), findsOneWidget);
      await _note(tester, 'الرقم ده مش بتاع الأسرة');

      expect(repo.decisions.single, (
        '1',
        EditRequestStatus.rejected,
        'الرقم ده مش بتاع الأسرة',
        false,
      ));
      expect(find.text('مرفوض'), findsOneWidget);
      expect(find.text('واردة'), findsOneWidget);
      expect(find.byKey(const ValueKey('edit-request-reject-1')), findsNothing);
    });

    testWidgets('owner approves without a note', (tester) async {
      final repo = _FakeRepo(incomingItems: [_request('1')]);
      await _pump(
        tester,
        EditRequestsView(repository: repo, clock: () => _now),
      );

      await tester.tap(find.byKey(const ValueKey('edit-request-approve-1')));
      await tester.pumpAndSettle();
      await _note(tester, '');

      expect(repo.decisions.single.$2, EditRequestStatus.approved);
      expect(
        find.text('بعد الموافقة عدّل بيانات الحالة بنفسك من صفحتها.'),
        findsOneWidget,
      );
    });

    testWidgets('a failed decision keeps the request pending', (tester) async {
      final repo = _FakeRepo(
        incomingItems: [_request('1')],
        decideError: const EditRequestFailure('permission_denied'),
      );
      await _pump(
        tester,
        EditRequestsView(repository: repo, clock: () => _now),
      );

      await tester.tap(find.byKey(const ValueKey('edit-request-approve-1')));
      await tester.pumpAndSettle();
      await _note(tester, '');

      expect(find.byKey(const ValueKey('edit-request-approve-1')), findsOne);
    });

    testWidgets('requester resubmits after a clarification', (tester) async {
      final repo = _FakeRepo(
        sentItems: [
          _request(
            '5',
            status: EditRequestStatus.clarification,
            decisionNote: 'ابعتوا الرقم كامل',
          ),
        ],
      );
      await _pump(
        tester,
        EditRequestsView(repository: repo, clock: () => _now),
      );

      await tester.tap(find.text('مرسلة'));
      await tester.pumpAndSettle();
      expect(find.text('ابعتوا الرقم كامل'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('edit-request-resubmit-5')));
      await tester.pumpAndSettle();
      expect(find.byType(EditRequestFormView), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('edit-request-submit')));
      await tester.pumpAndSettle();

      expect(repo.submitted.single.parentRequestId, '5');
      expect(repo.submitted.single.householdId, 'h-5');
      expect(find.byType(EditRequestFormView), findsNothing);
    });

    testWidgets('empty lists say so', (tester) async {
      await _pump(
        tester,
        EditRequestsView(repository: _FakeRepo(), clock: () => _now),
      );
      expect(
        find.text('لا توجد طلبات تعديل على ملفات جمعيتك.'),
        findsOneWidget,
      );
    });
  });

  group('EditRequestsView (admin)', () {
    testWidgets('admin approves an overdue request as admin', (tester) async {
      final old = _request(
        '9',
        createdAt: _now.subtract(const Duration(hours: 80)),
      );
      final repo = _FakeRepo(overdueItems: [old]);
      await _pump(
        tester,
        EditRequestsView(
          mode: EditRequestsMode.admin,
          repository: repo,
          clock: () => _now,
        ),
      );

      expect(find.text('متأخر أكثر من 72 ساعة'), findsOneWidget);
      // The admin approves or rejects; clarification is the owner's call.
      expect(
        find.byKey(const ValueKey('edit-request-clarify-9')),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('edit-request-approve-9')));
      await tester.pumpAndSettle();
      await _note(tester, '');

      expect(repo.decisions.single.$4, isTrue);
      expect(find.text('لا توجد طلبات متأخرة.'), findsOneWidget);
    });
  });

  group('EditRequestFormView', () {
    testWidgets('validates the note and reason, then sends', (tester) async {
      final repo = _FakeRepo();
      await _pump(
        tester,
        Navigator(
          onGenerateRoute: (_) => EditRequestFormView.route(
            EditRequestDraft(
              householdId: 'h1',
              caseCode: 'CASE-00001',
              nationalIdHash: 'a' * 64,
              ownerOrgId: 'charity-1',
              requesterOrgName: 'جمعية النور',
              note: '',
              reason: '',
            ),
            repository: repo,
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('edit-request-submit')));
      await tester.pumpAndSettle();
      expect(repo.submitted, isEmpty);
      expect(find.textContaining('اكتب من 5 إلى 1000 حرف'), findsOneWidget);

      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('edit-request-note')),
          matching: find.byType(EditableText),
        ),
        'العنوان الصحيح شارع النصر',
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('edit-request-reason')),
          matching: find.byType(EditableText),
        ),
        'زيارة ميدانية',
      );
      await tester.tap(find.byKey(const ValueKey('edit-request-submit')));
      await tester.pumpAndSettle();

      expect(repo.submitted.single.note, 'العنوان الصحيح شارع النصر');
      expect(repo.submitted.single.reason, 'زيارة ميدانية');
      expect(repo.submitted.single.parentRequestId, isNull);
    });
  });
}
