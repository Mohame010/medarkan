import 'package:medarkan/core/location/location_types.dart';

abstract interface class AppLocationService {
  Future<bool> isLocationServiceEnabled();
  Future<AppLocationPermission> checkPermission();
  Future<AppLocationPermission> requestPermission();
  Future<AppLocationAccuracyAuthorization> getAccuracyAuthorization();
  Stream<AppLocationReading> getPositionStream();
  Future<bool> openLocationSettings();
  Future<bool> openAppSettings();
}
