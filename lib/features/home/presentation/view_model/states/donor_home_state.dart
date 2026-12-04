import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/home/data/models/donor_home_data.dart';

/// The donor's home.
@immutable
class DonorHomeState {
  const DonorHomeState({
    this.status = ListLoadStatus.loading,
    this.data = const DonorHomeData(),
    this.errorCode,
  });

  final ListLoadStatus status;
  final DonorHomeData data;
  final String? errorCode;
}
