import 'package:flutter/foundation.dart';

/// Selected tab of the authenticated shell.
@immutable
class BottomNavState {
  const BottomNavState({this.selectedIndex = 0});

  final int selectedIndex;

  @override
  bool operator ==(Object other) =>
      other is BottomNavState && other.selectedIndex == selectedIndex;

  @override
  int get hashCode => selectedIndex.hashCode;
}
