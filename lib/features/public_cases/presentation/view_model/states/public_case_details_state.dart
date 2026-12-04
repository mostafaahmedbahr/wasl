import 'package:flutter/foundation.dart';

import 'package:wasl/features/public_cases/data/models/public_case_item.dart';

/// One published case being read again.
@immutable
class PublicCaseDetailsState {
  const PublicCaseDetailsState({
    this.item,
    this.isLoading = true,
    this.errorCode,
  });

  final PublicCaseItem? item;
  final bool isLoading;
  final String? errorCode;
}
