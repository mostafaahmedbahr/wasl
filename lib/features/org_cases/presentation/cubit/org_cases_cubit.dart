import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/org_cases_repository.dart';
import '../states/org_cases_state.dart';

class OrgCasesCubit extends Cubit<OrgCasesState> {
  OrgCasesCubit(OrgCasesRepository repository)
      : _repository = repository,
        super(const OrgCasesState());

  final OrgCasesRepository _repository;

  Future<void> load({String? orgId}) async {
    emit(state.copyWith(status: OrgCasesStatus.loading));
    try {
      final cases = await _repository.fetchCases(orgId: orgId);
      emit(state.copyWith(status: OrgCasesStatus.loaded, cases: cases));
    } catch (_) {
      emit(state.copyWith(status: OrgCasesStatus.error));
    }
  }
}