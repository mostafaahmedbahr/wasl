import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/presentation/models/modification_request.dart';
import '../states/requests_state.dart';

class RequestsCubit extends Cubit<RequestsState> {
  RequestsCubit() : super(const RequestsState());

  void statusChanged(String value) => emit(state.copyWith(status: value));

  void requestSelected(String? id) => emit(state.copyWith(selectedId: id));

  void decide(String id, String status) => emit(
        state.copyWith(
          items: state.items
              .map((item) => item.id == id ? item.copyWith(status: status) : item)
              .toList(),
        ),
      );

  void addRequest(Map<String, String> values) {
    final request = ModificationRequest(
      id: 'MR-${340 + state.items.length}',
      householdRef: values['household'] ?? '',
      direction: 'sent',
      field: values['field'] ?? '',
      oldValue: values['oldValue'] ?? '',
      newValue: values['newValue'] ?? '',
      status: 'pending',
      requester: 'جمعيتك',
      date: DateTime.now().toString().substring(0, 10),
    );
    emit(state.copyWith(items: [...state.items, request]));
  }
}
