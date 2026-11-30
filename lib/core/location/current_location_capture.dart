import 'dart:async';

import 'package:medarkan/core/location/location_service.dart';
import 'package:medarkan/core/location/location_types.dart';

class CurrentLocationCapture {
  CurrentLocationCapture(this._service);

  final AppLocationService _service;
  StreamSubscription<AppLocationReading>? _subscription;
  Completer<CapturedAppLocation>? _completer;
  int _generation = 0;

  Future<CapturedAppLocation> capture() async {
    final generation = ++_generation;
    await _cancelActive();
    if (_cancelled(generation)) return _cancelledResult;
    try {
      if (!await _service.isLocationServiceEnabled()) {
        return _result(AppLocationCaptureStatus.servicesDisabled);
      }
      if (_cancelled(generation)) return _cancelledResult;

      var permission = await _service.checkPermission();
      if (_cancelled(generation)) return _cancelledResult;
      if (permission == AppLocationPermission.denied) {
        permission = await _service.requestPermission();
        if (_cancelled(generation)) return _cancelledResult;
      }
      if (permission == AppLocationPermission.deniedForever) {
        return _result(AppLocationCaptureStatus.permissionDeniedForever);
      }
      if (permission == AppLocationPermission.denied) {
        return _result(AppLocationCaptureStatus.permissionDenied);
      }

      final authorization = await _service.getAccuracyAuthorization();
      if (_cancelled(generation)) return _cancelledResult;
      if (authorization == AppLocationAccuracyAuthorization.reduced) {
        return CapturedAppLocation(
          result: const AppLocationCaptureResult(
            AppLocationCaptureStatus.lowAccuracy,
            requiresPreciseLocation: true,
          ),
        );
      }

      final completer = Completer<CapturedAppLocation>();
      _completer = completer;
      _subscription = _service.getPositionStream().listen(
        (reading) => _accept(reading, completer),
        onError: (Object error, StackTrace stackTrace) {
          if (completer.isCompleted) return;
          completer.complete(
            _result(
              error is TimeoutException
                  ? AppLocationCaptureStatus.timedOut
                  : AppLocationCaptureStatus.failed,
            ),
          );
        },
        onDone: () {
          if (!completer.isCompleted) {
            completer.complete(_result(AppLocationCaptureStatus.timedOut));
          }
        },
        cancelOnError: true,
      );
      return await completer.future;
    } catch (_) {
      if (_cancelled(generation)) return _cancelledResult;
      return _result(AppLocationCaptureStatus.failed);
    } finally {
      await _cancelSubscription();
      _completer = null;
    }
  }

  Future<bool> openAppSettings() => _service.openAppSettings();

  Future<bool> openLocationSettings() => _service.openLocationSettings();

  Future<void> cancel() async {
    _generation++;
    await _cancelActive();
  }

  Future<void> _cancelActive() async {
    final completer = _completer;
    if (completer != null && !completer.isCompleted) {
      completer.complete(_cancelledResult);
    }
    await _cancelSubscription();
    _completer = null;
  }

  bool _cancelled(int generation) => generation != _generation;

  void _accept(
    AppLocationReading reading,
    Completer<CapturedAppLocation> completer,
  ) {
    if (completer.isCompleted) return;
    final valid =
        reading.latitude.isFinite &&
        reading.longitude.isFinite &&
        reading.accuracyMeters.isFinite &&
        reading.accuracyMeters >= 0 &&
        reading.latitude >= 21.5 &&
        reading.latitude <= 31.9 &&
        reading.longitude >= 24.5 &&
        reading.longitude <= 36.9;
    if (!valid || reading.accuracyMeters > 100) {
      completer.complete(
        CapturedAppLocation(
          result: const AppLocationCaptureResult(
            AppLocationCaptureStatus.lowAccuracy,
            requiresPreciseLocation: true,
          ),
        ),
      );
      return;
    }
    final quality = switch (reading.accuracyMeters) {
      <= 30 => AppLocationAccuracyQuality.excellent,
      <= 75 => AppLocationAccuracyQuality.good,
      _ => AppLocationAccuracyQuality.acceptable,
    };
    completer.complete(
      CapturedAppLocation(
        result: AppLocationCaptureResult(
          AppLocationCaptureStatus.ready,
          quality: quality,
        ),
        reading: reading,
      ),
    );
  }

  Future<void> _cancelSubscription() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  static CapturedAppLocation _result(AppLocationCaptureStatus status) =>
      CapturedAppLocation(result: AppLocationCaptureResult(status));

  static const _cancelledResult = CapturedAppLocation(
    result: AppLocationCaptureResult(AppLocationCaptureStatus.cancelled),
  );
}
