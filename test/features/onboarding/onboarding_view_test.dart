import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/lang/cubit/lang_cubit.dart';
import 'package:wasl/features/onboarding/presentation/views/onboarding_view.dart';

void main() {
  testWidgets('shows three slides and finishes onboarding', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<LangCubit>(
          create: (_) => LangCubit(),
          child: OnboardingView(
            nextBuilder: (_) => const Text('next-screen'),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('منصة واحدة تجمع الخير'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('خصوصية تحمي الأسر'), findsOneWidget);

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();
    expect(find.text('next-screen'), findsOneWidget);
  });
}
