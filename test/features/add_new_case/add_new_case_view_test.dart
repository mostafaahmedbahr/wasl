import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/features/add_new_case/data/models/case_draft.dart';
import 'package:wasl/features/add_new_case/data/repos/add_new_case_repository.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/cubit/add_case_cubit.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/cubit/add_case_form_cubit.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/states/add_case_state.dart';
import 'package:wasl/features/add_new_case/presentation/views/add_new_case_view.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_image_field.dart';
import 'package:wasl/features/edit_requests/presentation/views/edit_request_form_view.dart';

import '../../support/auth_test_harness.dart';

class _NoopCaseRepository implements AddNewCaseRepository {
  _NoopCaseRepository({this.createError, this.duplicates = const []});

  final CaseFailure? createError;
  final List<CaseDuplicate> duplicates;

  @override
  Future<List<CaseDuplicate>> findDuplicates(String nationalId) async =>
      duplicates;

  @override
  Future<CreatedCase> createCase(CaseDraft draft) async =>
      throw createError ?? UnimplementedError();

  @override
  Future<void> updateCase(HouseholdCase original, CaseDraft draft) async =>
      throw UnimplementedError();
}

const _charity = AppUser(
  uid: 'charity-1',
  email: 'charity@example.com',
  displayName: 'جمعية الخير',
  accountType: AccountType.charityOrg,
);

Future<void> _pumpCaseView(
  WidgetTester tester, {
  AddNewCaseRepository? repository,
}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await pumpAuthApp(
    tester,
    Scaffold(
      body: AddNewCaseView(
        user: _charity,
        repository: repository ?? _NoopCaseRepository(),
      ),
    ),
  );
}

Future<void> _goTo(WidgetTester tester, CaseFormStep step) async {
  tester.element(find.byType(Form)).read<AddCaseCubit>().goToStep(step);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a family of another charity offers an edit request', (
    tester,
  ) async {
    await _pumpCaseView(
      tester,
      repository: _NoopCaseRepository(
        duplicates: [
          CaseDuplicate.otherOrg(
            householdId: 'h-9',
            caseCode: 'CASE-00042',
            ownerOrgId: 'charity-2',
            nationalIdHash: 'a' * 64,
          ),
        ],
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'الرقم القومي').first,
      '29001011234567',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('case-duplicate-other-org')), findsOne);
    expect(find.text('هذه الأسرة مسجّلة لدى جمعية أخرى.'), findsOneWidget);
    expect(find.text('CASE-00042'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('case-request-edit-h-9')),
    );
    await tester.tap(find.byKey(const ValueKey('case-request-edit-h-9')));
    await tester.pumpAndSettle();

    final form = tester.widget<EditRequestFormView>(
      find.byType(EditRequestFormView),
    );
    expect(form.draft.householdId, 'h-9');
    expect(form.draft.ownerOrgId, 'charity-2');
    expect(form.draft.requesterOrgName, 'جمعية الخير');
  });

  // Framework assertions (e.g. a ListTile whose ink is hidden by a coloured
  // box) fail the test, so rendering every step guards against them.
  testWidgets('every step renders without framework errors', (tester) async {
    await _pumpCaseView(tester);
    for (final step in CaseFormStep.values) {
      await _goTo(tester, step);
      expect(tester.takeException(), isNull, reason: step.name);
    }
  });

  testWidgets('a yes/no switch row toggles', (tester) async {
    await _pumpCaseView(tester);
    await _goTo(tester, CaseFormStep.assessment);

    final debts = find.byType(SwitchListTile);
    await tester.ensureVisible(debts.first);
    await tester.tap(debts.first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('basics step has no image uploads', (tester) async {
    await _pumpCaseView(tester);

    expect(find.text('المرحلة 1 من 7'), findsOneWidget);
    expect(find.byType(CaseImageFormField), findsNothing);
    expect(find.textContaining('صورة شخصية'), findsNothing);
  });

  testWidgets('documents step shows ID and documents two per row', (
    tester,
  ) async {
    await _pumpCaseView(tester);
    await _goTo(tester, CaseFormStep.documents);

    expect(find.text('المرحلة 6 من 7'), findsOneWidget);
    final tiles = find.byType(CaseImageFormField);
    expect(tiles, findsNWidgets(4));

    final rects = [
      for (var index = 0; index < 4; index++) tester.getRect(tiles.at(index)),
    ];
    // Front/back share a row, medical/social research share the next one.
    expect(rects[0].top, rects[1].top);
    expect(rects[2].top, rects[3].top);
    expect(rects[2].top, greaterThan(rects[0].bottom));

    // Tapping an empty tile offers camera and gallery, but no remove.
    await tester.tap(find.text('اضغط للإرفاق').first);
    await tester.pumpAndSettle();
    expect(find.text('الكاميرا'), findsOneWidget);
    expect(find.text('المعرض'), findsOneWidget);
    expect(find.text('إزالة الصورة'), findsNothing);
  });

  testWidgets('documents step requires both ID card sides', (tester) async {
    await _pumpCaseView(tester);
    await _goTo(tester, CaseFormStep.documents);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    expect(find.text('هذه الصورة مطلوبة'), findsNWidgets(2));
    expect(find.text('المرحلة 6 من 7'), findsOneWidget);
  });

  testWidgets('review is its own step with a documents summary', (
    tester,
  ) async {
    await _pumpCaseView(tester);
    await _goTo(tester, CaseFormStep.review);

    expect(find.text('المرحلة 7 من 7'), findsOneWidget);
    expect(find.byType(CaseImageFormField), findsNothing);
    // The review scrolls; every row is built, some below the fold.
    expect(find.text('غير مرفق', skipOffstage: false), findsNWidgets(4));
  });

  testWidgets('a save error is shown as a toast', (tester) async {
    await _pumpCaseView(
      tester,
      repository: _NoopCaseRepository(
        createError: const CaseFailure('permission_denied'),
      ),
    );
    final form = find.byType(Form);
    await tester
        .element(form)
        .read<AddCaseCubit>()
        .submit(tester.element(form).read<AddCaseFormCubit>().form);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('لا تملك صلاحية حفظ الحالة.'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });
}
