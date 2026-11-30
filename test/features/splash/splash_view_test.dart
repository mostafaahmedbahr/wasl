import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/lang/cubit/lang_cubit.dart';
import 'package:wasl/features/splash/presentation/views/splash_view.dart';

void main() {
  testWidgets('shows the brand then hands off to the next screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<LangCubit>(
          create: (_) => LangCubit(),
          child: SplashView(
            duration: const Duration(milliseconds: 200),
            nextBuilder: (_) => const Text('next'),
          ),
        ),
      ),
    );

    await tester.pump();
    expect(find.text('وصل'), findsOneWidget);
    expect(find.text('معاً... نصل للخير'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('next'), findsOneWidget);
  });
}
