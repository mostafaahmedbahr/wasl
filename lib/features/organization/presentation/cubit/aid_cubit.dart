import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/presentation/models/aid_record.dart';
import '../states/aid_state.dart';

class AidCubit extends Cubit<AidState> {
  AidCubit() : super(const AidState());

  void filterChanged(String value) => emit(state.copyWith(filter: value));

  void queryChanged(String value) => emit(state.copyWith(query: value));

  void aidSelected(String? id) => emit(state.copyWith(selectedId: id));

  void statusUpdated(String id, String status) => emit(
        state.copyWith(
          items: state.items
              .map((item) => item.id == id ? item.copyWith(status: status) : item)
              .toList(),
        ),
      );

  void addAid(Map<String, String> values) {
    final aid = AidRecord(
      id: 'A-${4400 + state.items.length}',
      type: values['type'] ?? 'food',
      householdRef: values['household'] ?? '',
      value: values['value'] ?? '',
      date: DateTime.now().toString().substring(0, 10),
      status: 'planned',
      beneficiaries: int.tryParse(values['beneficiaries'] ?? '') ?? 1,
      note: '',
    );
    emit(state.copyWith(items: [...state.items, aid]));
  }
}
