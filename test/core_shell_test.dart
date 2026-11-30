import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/app.dart';
import 'package:wasl/core/lang/cubit/lang_cubit.dart';
import 'package:wasl/core/theme/cubit/theme_cubit.dart';

void main() {
  testWidgets('core shell renders in Arabic RTL', (tester) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<LangCubit>(create: (_) => LangCubit()),
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
        ],
        child: const WaslAppView(),
      ),
    );

    expect(find.text('وصل'), findsWidgets);
    expect(find.text('معاً... نصل للخير'), findsOneWidget);
    expect(find.text('Firebase جاهز'), findsOneWidget);

    final direction = Directionality.of(tester.element(find.byType(Scaffold)));
    expect(direction, TextDirection.rtl);
  });
}
