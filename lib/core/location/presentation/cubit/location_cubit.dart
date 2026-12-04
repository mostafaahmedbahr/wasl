import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/location/data/repos/location_repository.dart';
import 'package:wasl/core/location/presentation/states/location_state.dart';

/// Drives the "use my current location" action: loading, result, and the
/// permission/service errors with their settings shortcuts.
class LocationCubit extends Cubit<LocationState> {
  LocationCubit(this._repository) : super(const LocationState());

  final LocationRepository _repository;

  Future<void> locate({required bool isArabic}) async {
    if (state.isLoading) return;
    emit(
      LocationState(status: LocationStatus.loading, location: state.location),
    );

    try {
      final location = await _repository.currentLocation(isArabic: isArabic);
      if (!isClosed) {
        emit(LocationState(status: LocationStatus.success, location: location));
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          LocationState(
            status: LocationStatus.failure,
            location: state.location,
            errorCode: failure.code,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          LocationState(
            status: LocationStatus.failure,
            location: state.location,
            errorCode: 'location_unavailable',
          ),
        );
      }
    }
  }

  /// Opens the settings page that fixes the current error.
  Future<void> openSettings() async {
    if (state.needsLocationSettings) {
      await _repository.openLocationSettings();
    } else {
      await _repository.openAppSettings();
    }
  }

  void clearError() => emit(
    LocationState(
      status: state.hasLocation ? LocationStatus.success : LocationStatus.idle,
      location: state.location,
    ),
  );
}
