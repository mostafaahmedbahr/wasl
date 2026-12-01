import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/presentation/models/need_item.dart';
import '../states/needs_state.dart';

class NeedsCubit extends Cubit<NeedsState> {
  NeedsCubit() : super(const NeedsState());

  void categoryChanged(String value) => emit(state.copyWith(category: value));

  void priorityChanged(String value) => emit(state.copyWith(priority: value));

  void queryChanged(String value) => emit(state.copyWith(query: value));

  void needSelected(String? id) => emit(state.copyWith(selectedId: id));

  void addNeed(Map<String, String> values) {
    final need = NeedItem(
      id: 'N-${8900 + state.items.length}',
      title: values['title'] ?? '',
      category: values['category'] ?? 'food',
      priority: values['priority'] ?? 'medium',
      required: double.tryParse(values['required'] ?? '') ?? 0,
      collected: 0,
      householdRef: values['household'] ?? '',
    );
    emit(state.copyWith(items: [...state.items, need]));
  }
}
