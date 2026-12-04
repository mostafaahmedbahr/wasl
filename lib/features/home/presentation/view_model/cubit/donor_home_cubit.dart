import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/home/data/models/donor_home_data.dart';
import 'package:wasl/features/home/data/repos/home_repository.dart';
import 'package:wasl/features/home/presentation/view_model/states/donor_home_state.dart';

/// Follows the donor's donations and, for the cases they went to, the live
/// progress: a charity confirming a donation updates the totals and the bar
/// at once (HOME-1, DONOR-4).
class DonorHomeCubit extends Cubit<DonorHomeState> {
  DonorHomeCubit(this._repository) : super(const DonorHomeState());

  /// Cases followed live; the newest ones the donor gave to.
  static const int maxCases = 30;

  final HomeRepository _repository;
  StreamSubscription<List<Donation>>? _donations;
  StreamSubscription<Map<String, PublicCaseItem>>? _cases;
  List<String> _caseIds = const [];

  Future<void> load() async {
    await _donations?.cancel();
    _donations = _repository.watchMyDonations().listen(
      _onDonations,
      onError: (Object error) {
        if (isClosed) return;
        emit(
          DonorHomeState(
            status: state.status == ListLoadStatus.loaded
                ? ListLoadStatus.loaded
                : ListLoadStatus.failure,
            data: state.data,
            errorCode: error is Failure ? error.code : 'donations_load_failed',
          ),
        );
      },
    );
  }

  void _onDonations(List<Donation> donations) {
    if (isClosed) return;
    final data = DonorHomeData(donations: donations, cases: state.data.cases);
    emit(DonorHomeState(status: ListLoadStatus.loaded, data: data));
    final ids = data.supportedCaseIds.take(maxCases).toList(growable: false);
    if (!listEquals(ids, _caseIds)) _watchCases(ids);
  }

  void _watchCases(List<String> ids) {
    _caseIds = ids;
    _cases?.cancel();
    if (ids.isEmpty) return;
    _cases = _repository.watchCases(ids).listen(
      (cases) {
        if (isClosed) return;
        emit(
          DonorHomeState(
            status: ListLoadStatus.loaded,
            data: DonorHomeData(donations: state.data.donations, cases: cases),
          ),
        );
      },
      // The donations still show; only the progress bars are missing.
      onError: (Object _) {},
    );
  }

  @override
  Future<void> close() async {
    await _donations?.cancel();
    await _cases?.cancel();
    return super.close();
  }
}
