import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/services/onboarding_store.dart';
import 'package:wasl/features/bottom_nav/presentation/views/bottom_nav_view.dart';
import 'package:wasl/features/login/presentation/widgets/login_checking_session.dart';
import 'package:wasl/features/splash/presentation/views/app_launch.dart';

import '../../support/auth_test_harness.dart';

const _splash = Duration(milliseconds: 300);

Future<void> _launch(
  WidgetTester tester, {
  required OnboardingStore store,
  required FakeAuthRepository repository,
}) async {
  await tester.pumpWidget(
    authTestApp(
      AppLaunch(store: store, repository: repository, splashDuration: _splash),
      repositories: repository,
    ),
  );
  await tester.pump(_splash);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first launch: intro, then straight to sign-in; remembered', (
    tester,
  ) async {
    final store = MemoryOnboardingStore();
    await _launch(tester, store: store, repository: FakeAuthRepository());

    expect(find.text('منصة واحدة تجمع الخير'), findsOneWidget);

    await tester.tap(find.text('تخطي'));
    await tester.pump();
    // No "checking session" screen between the intro and sign-in.
    expect(find.byType(LoginCheckingSession), findsNothing);
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(store.seen, isTrue);
  });

  testWidgets('later launches skip the intro', (tester) async {
    await _launch(
      tester,
      store: MemoryOnboardingStore(seen: true),
      repository: FakeAuthRepository(),
    );

    expect(find.text('منصة واحدة تجمع الخير'), findsNothing);
    expect(find.byType(LoginCheckingSession), findsNothing);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });

  testWidgets('a saved session opens the app shell directly', (tester) async {
    await _launch(
      tester,
      store: MemoryOnboardingStore(seen: true),
      repository: FakeAuthRepository(
        session: const AppUser(
          uid: 'donor-1',
          email: 'ahmed@example.com',
          displayName: 'أحمد',
          accountType: AccountType.donor,
        ),
      ),
    );

    expect(find.byType(BottomNavView), findsOneWidget);
    expect(find.byType(LoginCheckingSession), findsNothing);
  });

  testWidgets('first launch with a saved session: intro, then the shell', (
    tester,
  ) async {
    await _launch(
      tester,
      store: MemoryOnboardingStore(),
      repository: FakeAuthRepository(
        session: const AppUser(
          uid: 'donor-1',
          email: 'ahmed@example.com',
          displayName: 'أحمد',
          accountType: AccountType.donor,
        ),
      ),
    );

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomNavView), findsOneWidget);
  });
}
