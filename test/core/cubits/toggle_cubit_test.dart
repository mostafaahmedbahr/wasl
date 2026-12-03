import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/cubits/toggle_cubit.dart';

void main() {
  test('toggles and sets the flag', () {
    final cubit = ToggleCubit(initialValue: true);
    cubit.toggle();
    expect(cubit.state, isFalse);
    cubit.set(true);
    expect(cubit.state, isTrue);
    cubit.close();
  });
}
