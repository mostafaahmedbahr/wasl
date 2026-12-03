import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/features/bottom_nav/presentation/cubit/bottom_nav_cubit.dart';

void main() {
  test('starts on the first tab and selects valid tabs only', () {
    final cubit = BottomNavCubit(tabCount: 4);
    expect(cubit.state.selectedIndex, 0);

    cubit.select(2);
    expect(cubit.state.selectedIndex, 2);

    cubit
      ..select(-1)
      ..select(4);
    expect(cubit.state.selectedIndex, 2);

    cubit.close();
  });
}
