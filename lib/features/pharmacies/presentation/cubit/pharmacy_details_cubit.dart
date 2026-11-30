import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_governorates_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/get_pharmacy_request_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/get_pharmacy_use_case.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_details_state.dart';

class PharmacyDetailsCubit extends Cubit<PharmacyDetailsState> {
  PharmacyDetailsCubit({
    required this.pharmacyId,
    required GetPharmacyUseCase getPharmacy,
    required GetPharmacyRequestUseCase getRequest,
    required GetGovernoratesUseCase getGovernorates,
  }) : _getPharmacy = getPharmacy,
       _getRequest = getRequest,
       _getGovernorates = getGovernorates,
       super(const PharmacyDetailsState());

  final String pharmacyId;
  final GetPharmacyUseCase _getPharmacy;
  final GetPharmacyRequestUseCase _getRequest;
  final GetGovernoratesUseCase _getGovernorates;

  Future<void> load({bool refresh = false}) async {
    emit(
      state.copyWith(
        status: refresh
            ? PharmacyDetailsStatus.refreshing
            : PharmacyDetailsStatus.loading,
        errorCode: () => null,
      ),
    );
    final pharmacyResult = await _getPharmacy(pharmacyId);
    final requestResult = await _getRequest(pharmacyId);
    final governoratesResult = await _getGovernorates();
    if (isClosed) return;
    if (pharmacyResult.isFailure ||
        requestResult.isFailure ||
        governoratesResult.isFailure) {
      final code =
          pharmacyResult.failureOrNull?.code ??
          requestResult.failureOrNull?.code ??
          governoratesResult.failureOrNull?.code ??
          'unknown';
      emit(
        state.copyWith(
          status: code == 'offline'
              ? PharmacyDetailsStatus.offline
              : PharmacyDetailsStatus.failure,
          errorCode: () => code,
        ),
      );
      return;
    }
    final pharmacy = pharmacyResult.dataOrNull;
    if (pharmacy == null) {
      emit(
        state.copyWith(
          status: PharmacyDetailsStatus.failure,
          errorCode: () => 'pharmacy_not_found',
        ),
      );
      return;
    }
    final governorates = governoratesResult.dataOrNull ?? const [];
    emit(
      state.copyWith(
        status: PharmacyDetailsStatus.loaded,
        pharmacy: () => pharmacy,
        request: () => requestResult.dataOrNull,
        governorate: () => governorates
            .where((item) => item.id == pharmacy.governorateId)
            .firstOrNull,
      ),
    );
  }
}
