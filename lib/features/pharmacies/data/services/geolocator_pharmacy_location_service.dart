import 'package:geolocator/geolocator.dart';
import 'package:medarkan/core/location/location_service.dart';
import 'package:medarkan/core/location/location_types.dart';

class GeolocatorPharmacyLocationService implements AppLocationService {
  static const _settings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 0,
    timeLimit: Duration(seconds: 15),
  );

  @override
  Future<AppLocationPermission> checkPermission() async =>
      _mapPermission(await Geolocator.checkPermission());

  @override
  Future<AppLocationAccuracyAuthorization>
  getAccuracyAuthorization() async =>
      switch (await Geolocator.getLocationAccuracy()) {
        LocationAccuracyStatus.precise =>
          AppLocationAccuracyAuthorization.precise,
        LocationAccuracyStatus.reduced =>
          AppLocationAccuracyAuthorization.reduced,
        LocationAccuracyStatus.unknown =>
          AppLocationAccuracyAuthorization.unknown,
      };

  @override
  Stream<AppLocationReading> getPositionStream() =>
      Geolocator.getPositionStream(locationSettings: _settings).map(
        (position) => AppLocationReading(
          latitude: position.latitude,
          longitude: position.longitude,
          accuracyMeters: position.accuracy,
        ),
      );

  @override
  Future<bool> isLocationServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  @override
  Future<AppLocationPermission> requestPermission() async =>
      _mapPermission(await Geolocator.requestPermission());

  static AppLocationPermission _mapPermission(
    LocationPermission permission,
  ) => switch (permission) {
    LocationPermission.denied => AppLocationPermission.denied,
    LocationPermission.deniedForever =>
      AppLocationPermission.deniedForever,
    LocationPermission.whileInUse => AppLocationPermission.whileInUse,
    LocationPermission.always => AppLocationPermission.always,
    LocationPermission.unableToDetermine => AppLocationPermission.denied,
  };
}
