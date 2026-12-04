import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import 'package:wasl/core/catalog/egypt_location_matcher.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/location/data/models/device_location.dart';
import 'package:wasl/core/location/data/repos/location_repository.dart';

/// [LocationRepository] backed by `geolocator` for the position and the
/// `geocoding` package (the platform's own Android/iOS geocoder, no API key)
/// for the address. Geocoding is best effort: when it is unavailable (web,
/// desktop, no network) the coordinates are still returned.
class DeviceLocationRepository implements LocationRepository {
  const DeviceLocationRepository();

  static const Duration _positionTimeout = Duration(seconds: 20);
  static const Duration _geocodeTimeout = Duration(seconds: 10);

  @override
  Future<DeviceLocation> currentLocation({required bool isArabic}) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure('location_service_disabled');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    switch (permission) {
      case LocationPermission.denied:
        throw const LocationFailure('location_permission_denied');
      case LocationPermission.deniedForever:
        throw const LocationFailure('location_permission_denied_forever');
      case LocationPermission.whileInUse:
      case LocationPermission.always:
      case LocationPermission.unableToDetermine:
        break;
    }

    final Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: _positionTimeout,
        ),
      );
    } on LocationServiceDisabledException {
      throw const LocationFailure('location_service_disabled');
    } on PermissionDeniedException {
      throw const LocationFailure('location_permission_denied');
    } catch (_) {
      throw const LocationFailure('location_unavailable');
    }

    final placemark = await _placemarkOf(position, isArabic: isArabic);
    final match = placemark == null
        ? const EgyptPlaceMatch()
        : EgyptLocationMatcher.match(
            governorateNames: [placemark.administrativeArea],
            cityNames: [
              placemark.subAdministrativeArea,
              placemark.locality,
              placemark.subLocality,
            ],
          );

    return DeviceLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      address: placemark == null ? null : formatAddress(placemark),
      governorateId: match.governorateId,
      cityId: match.cityId,
    );
  }

  Future<Placemark?> _placemarkOf(
    Position position, {
    required bool isArabic,
  }) async {
    try {
      final geocoding = Geocoding(locale: Locale(isArabic ? 'ar' : 'en'));
      final placemarks = await geocoding
          .placemarkFromCoordinates(position.latitude, position.longitude)
          .timeout(_geocodeTimeout);
      return placemarks.isEmpty ? null : placemarks.first;
    } catch (_) {
      // No platform geocoder, no network or no result: keep the coordinates.
      return null;
    }
  }

  /// "street, sub-locality, locality, governorate" without blanks or repeats.
  static String formatAddress(Placemark placemark) {
    final parts = <String>[];
    for (final part in [
      placemark.street,
      placemark.subLocality,
      placemark.locality,
      placemark.administrativeArea,
    ]) {
      final value = part?.trim() ?? '';
      if (value.isNotEmpty && !parts.contains(value)) parts.add(value);
    }
    return parts.join('، ');
  }

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
