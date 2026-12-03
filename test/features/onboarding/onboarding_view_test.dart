import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/cubit/lang_cubit.dart';
import 'package:wasl/core/responsive/app_screen_util.dart';
import 'package:wasl/features/onboarding/presentation/views/onboarding_view.dart';

Widget _app(Widget child) {
  return BlocProvider(
    create: (_) => LangCubit(),
    child: AppScreenUtil.init(
      child: MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppStrings.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: child,
      ),
    ),
  );
}

void main() {
  testWidgets('walks through the carousel and finishes', (tester) async {
    await tester.pumpWidget(_app(const OnboardingView()));
    await tester.pumpAndSettle();

    expect(find.text('منصة واحدة تجمع الخير'), findsOneWidget);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('خصوصية تحمي الأسر'), findsOneWidget);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('أثر واضح بثقة'), findsOneWidget);
    expect(find.text('ابدأ الآن'), findsOneWidget);

    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();
    expect(find.text('أهلاً بك في وصل'), findsOneWidget);

    await tester.tap(find.text('إعادة العرض'));
    await tester.pumpAndSettle();
    expect(find.text('منصة واحدة تجمع الخير'), findsOneWidget);
  });

  testWidgets('skip finishes the intro early', (tester) async {
    await tester.pumpWidget(_app(const OnboardingView()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();

    expect(find.text('أهلاً بك في وصل'), findsOneWidget);
  });
}
