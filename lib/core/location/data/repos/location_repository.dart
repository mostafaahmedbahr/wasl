import 'package:wasl/core/location/data/models/device_location.dart';

/// Reads the device location behind the platform permission flow.
abstract interface class LocationRepository {
  /// Asks for permission when needed, then returns the current position with
  /// a best-effort address. Throws `LocationFailure` with one of
  /// `location_service_disabled`, `location_permission_denied`,
  /// `location_permission_denied_forever` or `location_unavailable`.
  Future<DeviceLocation> currentLocation({required bool isArabic});

  /// Opens this app's settings page (after "denied forever").
  Future<bool> openAppSettings();

  /// Opens the system location settings (when the service is off).
  Future<bool> openLocationSettings();
}
