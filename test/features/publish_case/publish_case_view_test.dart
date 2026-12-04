import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/features/publish_case/data/models/publish_case_models.dart';
import 'package:wasl/features/publish_case/data/repos/publish_case_repository.dart';
import 'package:wasl/features/publish_case/presentation/views/publish_case_view.dart';

import '../../support/auth_test_harness.dart';
import '../cases/cases_test_support.dart';

class FakePublishCaseRepository implements PublishCaseRepository {
  FakePublishCaseRepository({this.approved = true, this.existing});

  final bool approved;
  PublicCase? existing;
  PublishCaseDraft? lastDraft;
  PublicCaseStatus? lastStatus;

  @override
  Future<PublishCaseContext> load(HouseholdCase householdCase) async =>
      PublishCaseContext(
        householdCase: householdCase,
        isApproved: approved,
        orgName: 'جمعية الخير',
        bankName: 'بنك مصر',
        bankAccountNumber: '1234567890',
        existing: existing,
      );

  @override
  Future<PublicCase> publish(
    PublishCaseContext context,
    PublishCaseDraft draft,
  ) async {
    lastDraft = draft;
    return existing = _publicCase(
      title: draft.title,
      story: draft.story,
      category: draft.category,
      amount: draft.requiredAmount,
      status: existing?.status ?? PublicCaseStatus.published,
    );
  }

  @override
  Future<PublicCase> setStatus(
    PublicCase publicCase,
    PublicCaseStatus status,
  ) async {
    lastStatus = status;
    return existing = _publicCase(
      title: publicCase.title,
      story: publicCase.story,
      category: publicCase.category,
      amount: publicCase.requiredAmount,
      status: status,
    );
  }
}

PublicCase _publicCase({
  String title = 'علاج ضغط لأب',
  String story = 'أب يعمل باليومية ويحتاج علاج ضغط شهري لا يقدر عليه.',
  NeedType category = NeedType.medical,
  num amount = 1500,
  PublicCaseStatus status = PublicCaseStatus.published,
}) => PublicCase(
  id: 'h1',
  ownerOrgId: 'charity-1',
  orgName: 'جمعية الخير',
  title: title,
  story: story,
  category: category,
  governorate: 'cairo',
  area: 'nasr_city',
  requiredAmount: amount,
  status: status,
);

Future<void> _pump(WidgetTester tester, FakePublishCaseRepository repo) =>
    pumpAuthApp(
      tester,
      PublishCaseView(householdCase: householdCase(), repository: repo),
    );

void main() {
  testWidgets('an unapproved charity cannot publish', (tester) async {
    await _pump(tester, FakePublishCaseRepository(approved: false));

    expect(
      find.text('النشر للمتبرعين يتاح بعد اعتماد الجمعية من إدارة التطبيق.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('publish-title')), findsNothing);
  });

  testWidgets('validates, then publishes the draft', (tester) async {
    final repo = FakePublishCaseRepository();
    await _pump(tester, repo);

    expect(find.textContaining('1234567890'), findsOneWidget);

    final submit = find.text('نشر الحالة');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(repo.lastDraft, isNull);

    await tester.enterText(
      find.byKey(const ValueKey('publish-title')),
      'علاج ضغط لأب',
    );
    await tester.enterText(
      find.byKey(const ValueKey('publish-story')),
      'أب يعمل باليومية ويحتاج علاج ضغط شهري لا يقدر عليه.',
    );
    await tester.enterText(
      find.byKey(const ValueKey('publish-amount')),
      '1500',
    );
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    final draft = repo.lastDraft!;
    expect(draft.title, 'علاج ضغط لأب');
    expect(draft.requiredAmount, 1500);
    // The urgent need's type is the default category.
    expect(draft.category, NeedType.medical);
    expect(find.text('إيقاف التبرعات مؤقتاً'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('حفظ التعديلات'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('حفظ التعديلات'), findsOneWidget);
  });

  testWidgets('pauses and resumes a published case', (tester) async {
    final repo = FakePublishCaseRepository(existing: _publicCase());
    await _pump(tester, repo);

    await tester.tap(find.text('إيقاف التبرعات مؤقتاً'));
    await tester.pumpAndSettle();
    expect(repo.lastStatus, PublicCaseStatus.paused);
    expect(find.text('استئناف النشر'), findsOneWidget);

    await tester.tap(find.text('استئناف النشر'));
    await tester.pumpAndSettle();
    expect(repo.lastStatus, PublicCaseStatus.published);
    expect(find.text('إيقاف التبرعات مؤقتاً'), findsOneWidget);
  });

  testWidgets('a closed case cannot be edited or resumed', (tester) async {
    await _pump(
      tester,
      FakePublishCaseRepository(
        existing: _publicCase(status: PublicCaseStatus.closed),
      ),
    );
    expect(find.textContaining('الحالة اتقفلت'), findsOneWidget);
    expect(find.byKey(const ValueKey('publish-title')), findsNothing);
    expect(find.text('استئناف النشر'), findsNothing);
  });
}
