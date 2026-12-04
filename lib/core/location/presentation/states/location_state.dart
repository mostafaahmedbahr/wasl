import 'package:flutter/foundation.dart';

import 'package:wasl/core/location/data/models/device_location.dart';

enum LocationStatus { idle, loading, success, failure }

@immutable
class LocationState {
  const LocationState({
    this.status = LocationStatus.idle,
    this.location,
    this.errorCode,
  });

  final LocationStatus status;
  final DeviceLocation? location;
  final String? errorCode;

  bool get isLoading => status == LocationStatus.loading;
  bool get hasLocation => location != null;

  /// Failures the user can only fix from system settings.
  bool get needsAppSettings =>
      errorCode == 'location_permission_denied_forever';
  bool get needsLocationSettings => errorCode == 'location_service_disabled';
}
