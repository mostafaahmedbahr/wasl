import 'package:flutter_bloc/flutter_bloc.dart';

import '../states/org_cases_state.dart';

class OrgCasesCubit extends Cubit<OrgCasesState> {
  OrgCasesCubit() : super(const OrgCasesState());

  void statusChanged(String value) => emit(state.copyWith(status: value));

  void queryChanged(String value) => emit(state.copyWith(query: value));

  void caseSelected(String? id) => emit(state.copyWith(selectedId: id));

  void statusUpdated(String id, String status) => emit(
        state.copyWith(
          items: state.items
              .map((item) => item.id == id ? item.copyWith(status: status) : item)
              .toList(),
        ),
      );
}
