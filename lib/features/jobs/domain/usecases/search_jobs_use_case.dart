import 'dart:math' as math;

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/location/current_location_capture.dart';
import 'package:medarkan/core/location/location_service.dart';
import 'package:medarkan/core/location/location_types.dart';
import 'package:medarkan/features/jobs/domain/entities/job_search_filters.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job_page.dart';
import 'package:medarkan/features/jobs/domain/repositories/seeker_job_repository.dart';

class SearchJobsUseCase {
  SearchJobsUseCase({
    required SeekerJobRepository repository,
    required AppLocationService locationService,
  }) : _repository = repository,
       _locationCapture = CurrentLocationCapture(locationService);

  final SeekerJobRepository _repository;
  final CurrentLocationCapture _locationCapture;
  double? _latitude;
  double? _longitude;

  bool get hasSessionLocation => _latitude != null && _longitude != null;

  Future<AppLocationCaptureResult> captureLocation() async {
    await clearLocation();
    final captured = await _locationCapture.capture();
    final reading = captured.reading;
    if (captured.result.status == AppLocationCaptureStatus.ready &&
        reading != null) {
      _latitude = _roundCoordinate(reading.latitude);
      _longitude = _roundCoordinate(reading.longitude);
    }
    return captured.result;
  }

  Future<ApiResult<SeekerJobPage>> search({
    required JobSearchFilters filters,
    SeekerJobCursor? after,
  }) {
    if (filters.radiusKm == null) {
      _latitude = null;
      _longitude = null;
    } else if (!hasSessionLocation) {
      return Future.value(
        const ApiResult.failure(
          ValidationFailure(
            message: 'location_required',
            code: 'location_required',
          ),
        ),
      );
    }
    return _repository.search(
      filters: filters,
      latitude: _latitude,
      longitude: _longitude,
      after: after,
    );
  }

  Future<void> clearLocation() async {
    await _locationCapture.cancel();
    _latitude = null;
    _longitude = null;
  }

  Future<bool> openAppSettings() => _locationCapture.openAppSettings();

  Future<bool> openLocationSettings() =>
      _locationCapture.openLocationSettings();

  Future<void> dispose() => clearLocation();

  static double _roundCoordinate(double value) {
    const precision = 1000;
    return (value * precision).round() / math.pow(10, 3);
  }
}
