import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/location/current_location_capture.dart';
import 'package:medarkan/core/location/location_types.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_location_service.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_repository.dart';

class CapturePharmacyLocationUseCase {
  CapturePharmacyLocationUseCase({
    required PharmacyLocationService locationService,
    required PharmacyRepository pharmacyRepository,
  }) : _capture = CurrentLocationCapture(locationService),
       _pharmacyRepository = pharmacyRepository;

  final CurrentLocationCapture _capture;
  final PharmacyRepository _pharmacyRepository;
  double? _latitude;
  double? _longitude;

  bool get hasPendingCoordinates => _latitude != null && _longitude != null;

  Future<AppLocationCaptureResult> capture() async {
    _clearCoordinates();
    final captured = await _capture.capture();
    final reading = captured.reading;
    if (captured.result.status == AppLocationCaptureStatus.ready &&
        reading != null) {
      _latitude = reading.latitude;
      _longitude = reading.longitude;
    }
    return captured.result;
  }

  Future<ApiResult<void>> confirm(String pharmacyId) async {
    try {
      final latitude = _latitude;
      final longitude = _longitude;
      if (latitude == null || longitude == null) {
        return const ApiResult.failure(
          ValidationFailure(
            message: 'location_not_captured',
            code: 'location_not_captured',
          ),
        );
      }
      return await _pharmacyRepository.setLocation(
        pharmacyId: pharmacyId,
        latitude: latitude,
        longitude: longitude,
      );
    } finally {
      _clearCoordinates();
    }
  }

  Future<bool> openAppSettings() => _capture.openAppSettings();

  Future<bool> openLocationSettings() =>
      _capture.openLocationSettings();

  Future<void> cancel() async {
    await _capture.cancel();
    _clearCoordinates();
  }

  void _clearCoordinates() {
    _latitude = null;
    _longitude = null;
  }
}
