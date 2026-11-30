import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/location/location_types.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/capture_pharmacy_location_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/get_pharmacy_use_case.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_location_state.dart';

class PharmacyLocationCubit extends Cubit<PharmacyLocationState> {
  PharmacyLocationCubit({
    required this.pharmacyId,
    required GetPharmacyUseCase getPharmacy,
    required CapturePharmacyLocationUseCase captureLocation,
  }) : _getPharmacy = getPharmacy,
       _captureLocation = captureLocation,
       super(const PharmacyLocationState());

  final String pharmacyId;
  final GetPharmacyUseCase _getPharmacy;
  final CapturePharmacyLocationUseCase _captureLocation;

  Future<void> load() async {
    emit(state.copyWith(status: PharmacyLocationStatus.loading));
    final result = await _getPharmacy(pharmacyId);
    if (isClosed) return;
    if (result.isFailure) {
      final code = result.failureOrNull?.code ?? 'unknown';
      emit(
        state.copyWith(
          status: code == 'offline'
              ? PharmacyLocationStatus.offline
              : PharmacyLocationStatus.loadFailed,
          errorCode: () => code,
        ),
      );
      return;
    }
    final pharmacy = result.dataOrNull;
    if (pharmacy == null) {
      emit(
        state.copyWith(
          status: PharmacyLocationStatus.loadFailed,
          errorCode: () => 'pharmacy_not_found',
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: pharmacy.locationLocked
            ? PharmacyLocationStatus.locked
            : PharmacyLocationStatus.rationale,
        pharmacyStatus: pharmacy.status,
        locationSet: pharmacy.locationSet,
        accuracyQuality: () => null,
        errorCode: () => null,
      ),
    );
  }

  Future<void> capture() async {
    emit(
      state.copyWith(
        status: PharmacyLocationStatus.locating,
        accuracyQuality: () => null,
        errorCode: () => null,
      ),
    );
    final result = await _captureLocation.capture();
    if (isClosed || result.status == AppLocationCaptureStatus.cancelled) {
      return;
    }
    emit(
      state.copyWith(
        status: switch (result.status) {
          AppLocationCaptureStatus.ready =>
            PharmacyLocationStatus.confirmation,
          AppLocationCaptureStatus.servicesDisabled =>
            PharmacyLocationStatus.servicesDisabled,
          AppLocationCaptureStatus.permissionDenied =>
            PharmacyLocationStatus.permissionDenied,
          AppLocationCaptureStatus.permissionDeniedForever =>
            PharmacyLocationStatus.permissionDeniedForever,
          AppLocationCaptureStatus.lowAccuracy =>
            PharmacyLocationStatus.lowAccuracy,
          AppLocationCaptureStatus.timedOut =>
            PharmacyLocationStatus.timedOut,
          AppLocationCaptureStatus.failed =>
            PharmacyLocationStatus.captureFailed,
          AppLocationCaptureStatus.cancelled => state.status,
        },
        accuracyQuality: () => result.quality,
      ),
    );
  }

  Future<void> confirm() async {
    emit(state.copyWith(status: PharmacyLocationStatus.saving));
    final result = await _captureLocation.confirm(pharmacyId);
    if (isClosed) return;
    if (result.isSuccess) {
      emit(state.copyWith(status: PharmacyLocationStatus.success));
      return;
    }
    final code = result.failureOrNull?.code ?? 'unknown';
    if (code == 'location_locked') {
      await load();
      return;
    }
    emit(
      state.copyWith(
        status: code == 'offline'
            ? PharmacyLocationStatus.offline
            : PharmacyLocationStatus.saveFailed,
        errorCode: () => code,
      ),
    );
  }

  Future<void> openLocationSettings() =>
      _captureLocation.openLocationSettings();

  Future<void> openAppSettings() => _captureLocation.openAppSettings();

  Future<void> retry() => capture();

  @override
  Future<void> close() async {
    await _captureLocation.cancel();
    return super.close();
  }
}
