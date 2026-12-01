import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/org_home_repository.dart';
import '../states/org_home_state.dart';

class OrgHomeCubit extends Cubit<OrgHomeState> {
  OrgHomeCubit(OrgHomeRepository repository)
      : _repository = repository,
        super(const OrgHomeState());

  final OrgHomeRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: OrgHomeStatus.loading));
    try {
      await _repository.fetch();
      emit(state.copyWith(status: OrgHomeStatus.loaded));
    } catch (_) {
      emit(state.copyWith(status: OrgHomeStatus.error));
    }
  }
}
