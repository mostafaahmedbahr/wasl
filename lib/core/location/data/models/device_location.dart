import 'package:flutter/foundation.dart';

/// The device's current position plus whatever the reverse geocoder could
/// tell us about it. Only [latitude]/[longitude] are guaranteed.
@immutable
class DeviceLocation {
  const DeviceLocation({
    required this.latitude,
    required this.longitude,
    this.address,
    this.governorateId,
    this.cityId,
  });

  final double latitude;
  final double longitude;

  /// Human-readable street address, or null when geocoding was unavailable.
  final String? address;

  /// `EgyptLocations` ids matched from the geocoder's place names.
  final String? governorateId;
  final String? cityId;

  bool get hasAddress => address != null && address!.trim().isNotEmpty;
}
