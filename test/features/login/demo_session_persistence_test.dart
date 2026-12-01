import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wasl/app.dart';
import 'package:wasl/core/di/dependencies.dart';
import 'package:wasl/core/services/demo_session_storage.dart';
import 'package:wasl/core/services/permissions.dart';
import 'package:wasl/features/donor/presentation/views/donor_shell.dart';
import 'package:wasl/features/login/data/models/app_user.dart';
import 'package:wasl/features/login/data/repos_impl/in_memory_auth_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('demo sign-in survives a repository restart', () async {
    final storage = await DemoSessionStorage.create();
    final first = InMemoryAuthRepository(storage: Future.value(storage));
    await first.restoreSession();
    await first.signIn(email: 'donor@wasl.eg', password: 'Donor123!');

    final second = InMemoryAuthRepository(storage: Future.value(storage));
    await second.restoreSession();

    expect((await second.currentUser())?.email, 'donor@wasl.eg');
  });

  testWidgets('a restored session skips onboarding and login', (tester) async {
    final storage = await DemoSessionStorage.create();
    await storage.saveSession(
      const AppUser(
        uid: 'demo-donor',
        email: 'donor@wasl.eg',
        displayName: 'متبرع',
        globalRole: GlobalRole.donor,
      ),
    );

    final dependencies = Dependencies();
    await dependencies.init(useFirebase: false);

    await tester.pumpWidget(WaslApp(dependencies: dependencies));
    await tester.pump(const Duration(milliseconds: 2800));
    await tester.pumpAndSettle();

    expect(find.text('تخطي'), findsNothing);
    expect(find.byType(DonorShell), findsOneWidget);
    expect(find.textContaining('متبرع'), findsWidgets);
  });
}
