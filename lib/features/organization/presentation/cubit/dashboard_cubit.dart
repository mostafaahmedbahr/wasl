import 'package:flutter_bloc/flutter_bloc.dart';

import '../states/dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit() : super(const DashboardState());

  void periodChanged(String period) => emit(state.copyWith(period: period));
}
