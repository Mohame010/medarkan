import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_governorates_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/list_my_pharmacies_use_case.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_list_state.dart';

class PharmacyListCubit extends Cubit<PharmacyListState> {
  PharmacyListCubit({
    required ListMyPharmaciesUseCase listPharmacies,
    required GetGovernoratesUseCase getGovernorates,
  }) : _listPharmacies = listPharmacies,
       _getGovernorates = getGovernorates,
       super(const PharmacyListState());

  final ListMyPharmaciesUseCase _listPharmacies;
  final GetGovernoratesUseCase _getGovernorates;

  Future<void> load({bool refresh = false}) async {
    emit(
      state.copyWith(
        status: refresh
            ? PharmacyListStatus.refreshing
            : PharmacyListStatus.loading,
        errorCode: () => null,
      ),
    );
    final pharmacies = await _listPharmacies();
    final governorates = await _getGovernorates();
    if (isClosed) return;
    if (pharmacies.isFailure || governorates.isFailure) {
      final failure = pharmacies.failureOrNull ?? governorates.failureOrNull;
      emit(
        state.copyWith(
          status: failure?.code == 'offline'
              ? PharmacyListStatus.offline
              : PharmacyListStatus.failure,
          errorCode: () => failure?.code ?? 'unknown',
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: PharmacyListStatus.loaded,
        pharmacies: pharmacies.dataOrNull ?? const [],
        governorates: governorates.dataOrNull ?? const [],
        errorCode: () => null,
      ),
    );
  }
}
