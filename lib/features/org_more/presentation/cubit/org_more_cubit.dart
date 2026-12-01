import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/org_more_repository.dart';
import '../states/org_more_state.dart';

class OrgMoreCubit extends Cubit<OrgMoreState> {
  OrgMoreCubit(OrgMoreRepository repository)
      : _repository = repository,
        super(const OrgMoreState());

  final OrgMoreRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: OrgMoreStatus.loading));
    try {
      await _repository.fetch();
      emit(state.copyWith(status: OrgMoreStatus.loaded));
    } catch (_) {
      emit(state.copyWith(status: OrgMoreStatus.error));
    }
  }
}
