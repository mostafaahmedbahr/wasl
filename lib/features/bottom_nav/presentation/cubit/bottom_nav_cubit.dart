import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/features/bottom_nav/presentation/states/bottom_nav_state.dart';

/// Owns the selected bottom-nav tab so the body and the bar always agree.
class BottomNavCubit extends Cubit<BottomNavState> {
  BottomNavCubit({required this.tabCount}) : super(const BottomNavState());

  final int tabCount;

  void select(int index) {
    if (index < 0 || index >= tabCount) return;
    if (index == state.selectedIndex) return;
    emit(BottomNavState(selectedIndex: index));
  }
}
