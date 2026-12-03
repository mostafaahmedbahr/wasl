import 'package:flutter/foundation.dart';

/// UI-side state of the add-case wizard form.
///
/// The field values themselves live in the cubit-owned `AddCaseFormData`
/// (text controllers + selections). Every mutation bumps [revision] so the
/// wizard rebuilds through the cubit instead of `setState`.
@immutable
class AddCaseFormState {
  const AddCaseFormState({
    this.revision = 0,
    this.isPickingImage = false,
    this.generation = 0,
  });

  /// Incremented on every form mutation.
  final int revision;

  /// True while the image picker is open, to block double taps.
  final bool isPickingImage;

  /// Incremented when the whole form is reset, so the view rebuilds a fresh
  /// `Form` (new key, no stale validation errors).
  final int generation;

  AddCaseFormState copyWith({
    int? revision,
    bool? isPickingImage,
    int? generation,
  }) {
    return AddCaseFormState(
      revision: revision ?? this.revision,
      isPickingImage: isPickingImage ?? this.isPickingImage,
      generation: generation ?? this.generation,
    );
  }
}
