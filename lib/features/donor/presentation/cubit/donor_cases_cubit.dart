import 'package:flutter_bloc/flutter_bloc.dart';

import '../states/donor_cases_state.dart';

class DonorCasesCubit extends Cubit<DonorCasesState> {
  DonorCasesCubit() : super(const DonorCasesState());

  void queryChanged(String value) => emit(state.copyWith(query: value));

  void categorySelected(String value) =>
      emit(state.copyWith(category: value, clearSelection: true));

  void urgentToggled() =>
      emit(state.copyWith(urgentOnly: !state.urgentOnly, clearSelection: true));

  void urgentChanged(bool value) =>
      emit(state.copyWith(urgentOnly: value, clearSelection: true));

  void caseSelected(String id) => emit(state.copyWith(selectedCaseId: id));

  void reset() =>
      emit(const DonorCasesState());
}
