import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/core/cases/data/services/live_public_cases.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/public_cases/data/repos/public_cases_repository.dart';
import 'package:wasl/features/public_cases/presentation/view_model/states/public_case_details_state.dart';

/// One published case. With [live] it follows the case and its funding, so
/// a donation the charity confirms (or the case closing) shows at once;
/// otherwise it reads the case once.
class PublicCaseDetailsCubit extends Cubit<PublicCaseDetailsState> {
  PublicCaseDetailsCubit(
    this._repository,
    this.caseId, {
    PublicCaseItem? initial,
    this.live,
  }) : super(PublicCaseDetailsState(item: initial));

  final PublicCasesRepository _repository;

  /// Live updates (DONOR-4); `null` reads once.
  final LivePublicCases? live;
  final String caseId;
  StreamSubscription<PublicCaseItem?>? _subscription;

  Future<void> load() async {
    emit(PublicCaseDetailsState(item: state.item));
    final live = this.live;
    if (live != null) {
      await _subscription?.cancel();
      _subscription = live
          .watchCase(caseId)
          .listen(
            (item) {
              if (isClosed) return;
              emit(
                item == null
                    ? PublicCaseDetailsState(
                        item: state.item,
                        isLoading: false,
                        errorCode: 'case_not_found',
                      )
                    : PublicCaseDetailsState(item: item, isLoading: false),
              );
            },
            onError: (Object error) {
              if (isClosed) return;
              emit(
                PublicCaseDetailsState(
                  item: state.item,
                  isLoading: false,
                  errorCode: error is Failure
                      ? error.code
                      : 'public_cases_load_failed',
                ),
              );
            },
          );
      return;
    }
    try {
      final item = await _repository.caseById(caseId);
      if (!isClosed) {
        emit(PublicCaseDetailsState(item: item, isLoading: false));
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          PublicCaseDetailsState(
            item: state.item,
            isLoading: false,
            errorCode: failure.code,
          ),
        );
      }
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
