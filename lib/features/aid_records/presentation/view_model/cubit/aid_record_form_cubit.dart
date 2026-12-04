import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/cases/data/models/aid_record.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/aid_records/data/models/aid_record_draft.dart';
import 'package:wasl/features/aid_records/data/repos/aid_records_repository.dart';
import 'package:wasl/features/aid_records/presentation/view_model/states/aid_record_form_state.dart';

/// Records delivered aid, or a correction of [correcting] (AID-7).
class AidRecordFormCubit extends Cubit<AidRecordFormState> {
  AidRecordFormCubit(
    this._repository,
    this.householdCase, {
    this.correcting,
    DateTime? today,
  }) : super(
         AidRecordFormState(
           type: correcting?.type ?? _defaultType(householdCase),
           deliveryMethod:
               correcting?.deliveryMethod ?? DeliveryMethod.inPerson,
           date: correcting?.date ?? today ?? DateTime.now(),
         ),
       );

  final AidRecordsRepository _repository;
  final HouseholdCase householdCase;
  final AidRecord? correcting;

  /// The case's urgent-first need type.
  static NeedType _defaultType(HouseholdCase item) {
    final needs = item.needs;
    if (needs.isEmpty) return NeedType.financial;
    final urgent = needs.where((n) => n.priority == NeedPriority.urgent);
    return (urgent.isEmpty ? needs.first : urgent.first).type;
  }

  void setType(NeedType value) => emit(state.copyWith(type: value));

  void setMethod(DeliveryMethod value) =>
      emit(state.copyWith(deliveryMethod: value));

  void setDate(DateTime? value) =>
      emit(state.copyWith(date: value, clearDate: value == null));

  /// Returns false when a picker is already open.
  bool startPicking() {
    if (state.isPicking || state.isSaving) return false;
    emit(state.copyWith(isPicking: true));
    return true;
  }

  Future<void> setProof(XFile? file) async {
    if (file == null) {
      emit(state.copyWith(isPicking: false));
      return;
    }
    final bytes = await file.readAsBytes();
    if (!isClosed) {
      emit(state.copyWith(proof: file, proofBytes: bytes, isPicking: false));
    }
  }

  void pickFailed() {
    if (isClosed) return;
    emit(
      state
          .copyWith(isPicking: false)
          .withResult(errorCode: 'image_pick_failed'),
    );
  }

  void removeProof() => emit(state.copyWith(clearProof: true));

  Future<void> save({
    required double? value,
    required double? quantity,
    required String notes,
  }) async {
    final date = state.date;
    if (date == null || state.isSaving) return;
    emit(state.copyWith(isSaving: true));
    try {
      await _repository.add(
        householdCase,
        AidRecordDraft(
          type: state.type,
          value: value,
          quantity: quantity,
          date: date,
          deliveryMethod: state.deliveryMethod,
          notes: notes,
          proof: state.proof,
          supersedes: correcting,
        ),
      );
      if (!isClosed) emit(state.withResult(saved: true));
    } on Failure catch (failure) {
      if (!isClosed) emit(state.withResult(errorCode: failure.code));
    }
  }
}
