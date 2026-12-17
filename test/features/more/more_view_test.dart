import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/config/app_config.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/lang/cubit/lang_cubit.dart';
import 'package:wasl/core/services/link_opener.dart';
import 'package:wasl/features/more/presentation/views/more_view.dart';

import '../../support/auth_test_harness.dart';

AppUser _user() => const AppUser(
  uid: 'uid-1',
  email: 'sara@example.com',
  displayName: 'سارة أحمد',
  accountType: AccountType.donor,
  governorate: 'cairo',
  area: 'nasr_city',
  phoneMasked: '010****5678',
  donorInterests: ['food'],
);

void main() {
  testWidgets('opens profile details in their own view', (tester) async {
    await pumpAuthApp(tester, Scaffold(body: MoreView(user: _user())));

    await tester.tap(find.text('الملف الشخصي'));
    await tester.pumpAndSettle();

    expect(find.text('سارة أحمد'), findsOneWidget);
    expect(find.text('sara@example.com'), findsOneWidget);
    expect(find.text('القاهرة'), findsOneWidget);
    expect(find.text('مدينة نصر'), findsOneWidget);
    expect(find.text('غذائية'), findsOneWidget);
  });

  testWidgets('confirms sign out from the more tab', (tester) async {
    var signedOut = false;
    await pumpAuthApp(
      tester,
      Scaffold(
        body: MoreView(user: _user(), onSignOut: () => signedOut = true),
      ),
    );

    final signOut = find.widgetWithText(OutlinedButton, 'تسجيل الخروج');
    await tester.scrollUntilVisible(signOut, 300);
    await tester.ensureVisible(signOut);
    await tester.pumpAndSettle();
    await tester.tap(signOut);
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الخروج؟'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'تسجيل الخروج'));
    await tester.pumpAndSettle();

    expect(signedOut, isTrue);
  });

  testWidgets('changes the language from a bottom sheet', (tester) async {
    await pumpAuthApp(tester, Scaffold(body: MoreView(user: _user())));
    final cubit = tester.element(find.byType(MoreView)).read<LangCubit>();

    final language = find.text('اللغة');
    await tester.scrollUntilVisible(language, 300);
    await tester.tap(language);
    await tester.pumpAndSettle();
    expect(find.text('اختر لغة التطبيق'), findsOneWidget);

    // Picking the current language just closes the sheet.
    await tester.tap(find.text('العربية').last);
    await tester.pumpAndSettle();
    expect(find.text('اختر لغة التطبيق'), findsNothing);
    expect(cubit.state.isArabic, isTrue);

    await tester.tap(language);
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(cubit.state.locale.languageCode, 'en');
  });

  testWidgets('opens the hosted privacy policy', (tester) async {
    await pumpAuthApp(tester, Scaffold(body: MoreView(user: _user())));

    final privacy = find.text('سياسة الخصوصية');
    await tester.scrollUntilVisible(privacy, 300);
    await tester.ensureVisible(privacy);
    await tester.pumpAndSettle();
    await tester.tap(privacy);
    await tester.pumpAndSettle();

    final opener = sl<LinkOpener>() as FakeLinkOpener;
    expect(opener.opened, [Uri.parse(AppConfig.privacyPolicyUrl)]);
  });
}
