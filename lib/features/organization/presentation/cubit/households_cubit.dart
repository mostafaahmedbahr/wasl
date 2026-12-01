import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/presentation/models/household.dart';
import '../states/households_state.dart';

class HouseholdsCubit extends Cubit<HouseholdsState> {
  HouseholdsCubit() : super(const HouseholdsState());

  void queryChanged(String value) => emit(state.copyWith(query: value));

  void statusChanged(String value) => emit(state.copyWith(status: value));

  void householdSelected(String? reference) =>
      emit(state.copyWith(selectedRef: reference));

  void addHousehold(Map<String, String> values) {
    final household = Household(
      reference: 'HH-${2050 + state.items.length}',
      headName: values['name'] ?? '',
      idLast4: (values['idLast4'] ?? '').padLeft(4, '0'),
      city: values['city'] ?? '',
      phone: values['phone'] ?? '',
      membersCount: int.tryParse(values['members'] ?? '') ?? 1,
      status: 'pending',
      notes: '',
      members: const [],
      documents: const [],
    );
    emit(state.copyWith(items: [...state.items, household]));
  }
}
