import 'package:flutter_bloc/flutter_bloc.dart';

import '../states/donor_nav_state.dart';

class DonorNavCubit extends Cubit<DonorNavState> {
  DonorNavCubit() : super(const DonorNavState(DonorTab.home));

  void open(DonorTab tab) => emit(DonorNavState(tab));
}
