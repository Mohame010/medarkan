import 'package:equatable/equatable.dart';
import 'package:medarkan/core/location/location_types.dart';

enum PharmacyLocationStatus {
  initial,
  loading,
  rationale,
  locating,
  servicesDisabled,
  permissionDenied,
  permissionDeniedForever,
  lowAccuracy,
  timedOut,
  captureFailed,
  confirmation,
  saving,
  success,
  locked,
  offline,
  loadFailed,
  saveFailed,
}

class PharmacyLocationState extends Equatable {
  const PharmacyLocationState({
    this.status = PharmacyLocationStatus.initial,
    this.pharmacyStatus,
    this.locationSet = false,
    this.accuracyQuality,
    this.errorCode,
  });

  final PharmacyLocationStatus status;
  final String? pharmacyStatus;
  final bool locationSet;
  final AppLocationAccuracyQuality? accuracyQuality;
  final String? errorCode;

  bool get isVerifiedWithoutLocation =>
      pharmacyStatus == 'verified' && !locationSet;

  PharmacyLocationState copyWith({
    PharmacyLocationStatus? status,
    String? pharmacyStatus,
    bool? locationSet,
    AppLocationAccuracyQuality? Function()? accuracyQuality,
    String? Function()? errorCode,
  }) => PharmacyLocationState(
    status: status ?? this.status,
    pharmacyStatus: pharmacyStatus ?? this.pharmacyStatus,
    locationSet: locationSet ?? this.locationSet,
    accuracyQuality: accuracyQuality == null
        ? this.accuracyQuality
        : accuracyQuality(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
  );

  @override
  List<Object?> get props => [
    status,
    pharmacyStatus,
    locationSet,
    accuracyQuality,
    errorCode,
  ];
}
