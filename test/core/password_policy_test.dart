import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wasl/core/lang/cubit/lang_cubit.dart';
import 'package:wasl/core/responsive/app_screen_util.dart';
import 'package:wasl/core/validators/input_validators.dart';
import 'package:wasl/core/validators/password_policy.dart';
import 'package:wasl/core/widgets/password_strength_checklist.dart';

Widget _host(PasswordCheck check) => BlocProvider(
  create: (_) => LangCubit()..setLocale(const Locale('en')),
  child: AppScreenUtil.init(
    child: MaterialApp(
      home: Scaffold(body: PasswordStrengthChecklist(check: check)),
    ),
  ),
);

void main() {
  group('PasswordCheck', () {
    test('reports each missing rule and the strength', () {
      expect(PasswordCheck('').strength, PasswordStrength.empty);

      final weak = PasswordCheck('abc');
      expect(weak.missing, [
        PasswordRule.minLength,
        PasswordRule.uppercase,
        PasswordRule.digit,
        PasswordRule.symbol,
      ]);
      expect(weak.strength, PasswordStrength.weak);

      expect(PasswordCheck('Abcdefg1').strength, PasswordStrength.fair);
      expect(PasswordCheck('Secret1!x').strength, PasswordStrength.good);
      expect(PasswordCheck('Secret1!xLong').strength, PasswordStrength.strong);
    });

    test('any non-alphanumeric character counts as a symbol', () {
      expect(PasswordRule.symbol.isMetBy('Pass_word'), isTrue);
      expect(PasswordRule.symbol.isMetBy('Pass-word'), isTrue);
      expect(PasswordRule.symbol.isMetBy('Password 1'), isFalse);
      expect(isStrongPassword('Secret_123'), isTrue);
      expect(isStrongPassword('Secret123'), isFalse);
    });
  });

  group('PasswordStrengthChecklist', () {
    testWidgets('checks off satisfied rules and labels the strength', (
      tester,
    ) async {
      await tester.pumpWidget(_host(PasswordCheck('abcdefgh')));
      await tester.pumpAndSettle();

      // Length and lowercase are met; the other three are not.
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(2));
      expect(find.byIcon(Icons.circle_outlined), findsNWidgets(3));
      expect(find.text('Weak'), findsOneWidget);

      await tester.pumpWidget(_host(PasswordCheck('Secret1!x')));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_rounded), findsNWidgets(5));
      expect(find.byIcon(Icons.circle_outlined), findsNothing);
      expect(find.text('Good'), findsOneWidget);
    });
  });
}
