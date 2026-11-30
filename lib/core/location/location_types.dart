enum AppLocationPermission { denied, deniedForever, whileInUse, always }

enum AppLocationAccuracyAuthorization { precise, reduced, unknown }

enum AppLocationAccuracyQuality { excellent, good, acceptable }

enum AppLocationCaptureStatus {
  ready,
  servicesDisabled,
  permissionDenied,
  permissionDeniedForever,
  lowAccuracy,
  timedOut,
  failed,
  cancelled,
}

final class AppLocationReading {
  const AppLocationReading({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
  });

  final double latitude;
  final double longitude;
  final double accuracyMeters;
}

final class AppLocationCaptureResult {
  const AppLocationCaptureResult(
    this.status, {
    this.quality,
    this.requiresPreciseLocation = false,
  });

  final AppLocationCaptureStatus status;
  final AppLocationAccuracyQuality? quality;
  final bool requiresPreciseLocation;
}

final class CapturedAppLocation {
  const CapturedAppLocation({required this.result, this.reading});

  final AppLocationCaptureResult result;
  final AppLocationReading? reading;
}
