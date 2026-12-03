import 'package:flutter_bloc/flutter_bloc.dart';

/// Minimal on/off cubit for purely visual toggles, such as revealing a
/// password field, so widgets never need `setState` for a single flag.
class ToggleCubit extends Cubit<bool> {
  ToggleCubit({bool initialValue = false}) : super(initialValue);

  void toggle() => emit(!state);

  void set(bool value) => emit(value);
}
