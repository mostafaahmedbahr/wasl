import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/case_details/data/repos/case_details_repository.dart';
import 'package:wasl/features/cases/presentation/view_model/cubit/cases_cubit.dart';
import 'package:wasl/features/cases/presentation/views/cases_view.dart';

import '../../support/auth_test_harness.dart';
import 'cases_test_support.dart';

const _charity = AppUser(
  uid: 'charity-1',
  email: 'khair@example.com',
  displayName: 'جمعية الخير',
  accountType: AccountType.charityOrg,
);

Future<void> _pump(WidgetTester tester, Widget view) async {
  tester.view.physicalSize = const Size(390 * 3, 900 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await pumpAuthApp(tester, Scaffold(body: view));
}

void main() {
  testWidgets('lists the charity cases with status chips', (tester) async {
    await _pump(
      tester,
      CasesView(user: _charity, repository: FakeCasesRepository()),
    );

    expect(find.text('حالات الجمعية'), findsOneWidget);
    expect(find.text('CASE-00001'), findsOneWidget);
    expect(find.text('محمود سعيد علي حسن'), findsOneWidget);
    expect(find.text('الكل (3)'), findsOneWidget);
    expect(find.text('جديدة (1)'), findsOneWidget);
    expect(find.text('تحت المراجعة (1)'), findsOneWidget);
    // Statuses with no case get no chip.
    expect(find.textContaining('مرفوضة'), findsNothing);
    expect(find.textContaining('أسرة من 4 أفراد'), findsNWidgets(3));
  });

  testWidgets('searches by name, last 4 ID digits and phone', (tester) async {
    await _pump(
      tester,
      CasesView(user: _charity, repository: FakeCasesRepository()),
    );
    final search = find.byType(TextFormField);

    await tester.enterText(search, 'فاطمة');
    await tester.pumpAndSettle();
    expect(find.text('CASE-00002'), findsOneWidget);
    expect(find.text('CASE-00001'), findsNothing);

    await tester.enterText(search, '1111');
    await tester.pumpAndSettle();
    expect(find.text('CASE-00003'), findsOneWidget);
    expect(find.text('CASE-00002'), findsNothing);

    await tester.enterText(search, '0115555');
    await tester.pumpAndSettle();
    expect(find.text('CASE-00002'), findsOneWidget);
    expect(find.text('CASE-00003'), findsNothing);

    await tester.enterText(search, 'لا يوجد');
    await tester.pumpAndSettle();
    expect(find.text('لا توجد حالات مطابقة'), findsOneWidget);
  });

  testWidgets('filters by status', (tester) async {
    await _pump(
      tester,
      CasesView(user: _charity, repository: FakeCasesRepository()),
    );

    await tester.ensureVisible(find.text('معتمدة (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('معتمدة (1)'));
    await tester.pumpAndSettle();
    expect(find.text('CASE-00003'), findsOneWidget);
    expect(find.text('CASE-00001'), findsNothing);

    await tester.ensureVisible(find.text('الكل (3)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الكل (3)'));
    await tester.pumpAndSettle();
    expect(find.text('CASE-00001'), findsOneWidget);
  });

  testWidgets('empty list explains how to add a case', (tester) async {
    await _pump(
      tester,
      CasesView(
        user: _charity,
        repository: FakeCasesRepository(cases: []),
      ),
    );
    expect(find.textContaining('أضف أول حالة'), findsOneWidget);
  });

  testWidgets('a failed load shows why and retries', (tester) async {
    final repository = FakeCasesRepository(
      error: const CaseFailure('permission_denied'),
    );
    await _pump(tester, CasesView(user: _charity, repository: repository));

    expect(
      find.textContaining('لا تملك صلاحية عرض هذه الحالات'),
      findsOneWidget,
    );

    repository.error = null;
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();
    expect(find.text('CASE-00001'), findsOneWidget);
  });

  testWidgets('a case added elsewhere reloads the list', (tester) async {
    final repository = FakeCasesRepository(cases: []);
    final changes = StreamController<String>.broadcast();
    addTearDown(changes.close);
    await _pump(
      tester,
      CasesView(
        user: _charity,
        repository: repository,
        changes: changes.stream,
      ),
    );
    expect(find.text('CASE-00001'), findsNothing);

    repository.cases = sampleCases();
    changes.add('h1');
    await tester.pumpAndSettle();
    expect(find.text('CASE-00001'), findsOneWidget);
  });

  testWidgets('tapping a case opens its details', (tester) async {
    final cases = sampleCases();
    sl.registerSingleton<CaseDetailsRepository>(
      FakeCaseDetailsRepository(byId: {'h2': cases[1]}),
    );
    await _pump(
      tester,
      CasesView(
        user: _charity,
        repository: FakeCasesRepository(cases: cases),
      ),
    );

    await tester.tap(find.text('فاطمة يوسف محمد'));
    await tester.pumpAndSettle();
    expect(find.text('تفاصيل الحالة'), findsOneWidget);
    expect(find.text('CASE-00002'), findsOneWidget);
  });

  testWidgets('a donor sees the published cases, not the charity list', (
    tester,
  ) async {
    final repository = FakeCasesRepository();
    await _pump(
      tester,
      CasesView(
        user: const AppUser(
          uid: 'donor-1',
          email: 'ahmed@example.com',
          displayName: 'أحمد',
          accountType: AccountType.donor,
        ),
        repository: repository,
      ),
    );
    expect(find.text('حالات تحتاج دعمك'), findsOneWidget);
    expect(repository.calls, 0);
  });

  test('loadMore appends the next page once', () async {
    final many = [
      for (var i = 1; i <= 5; i++)
        householdCase(id: 'h$i', code: 'CASE-0000$i'),
    ];
    final cubit = CasesCubit(FakeCasesRepository(cases: many), pageSize: 2);
    addTearDown(cubit.close);

    await cubit.load();
    expect(cubit.state.items.map((c) => c.id), ['h1', 'h2']);
    expect(cubit.state.hasMore, isTrue);

    await cubit.loadMore();
    await cubit.loadMore();
    expect(cubit.state.items.map((c) => c.id), ['h1', 'h2', 'h3', 'h4', 'h5']);
    expect(cubit.state.hasMore, isFalse);
  });
}
