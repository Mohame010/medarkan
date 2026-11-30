import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/auth/domain/usecases/get_my_roles_use_case.dart';

enum PharmacyOwnerGateState { loading, allowed, denied, failure }

class PharmacyOwnerGateCubit extends Cubit<PharmacyOwnerGateState> {
  PharmacyOwnerGateCubit({required GetMyRolesUseCase getRoles})
    : _getRoles = getRoles,
      super(PharmacyOwnerGateState.loading);

  final GetMyRolesUseCase _getRoles;

  Future<void> load() async {
    emit(PharmacyOwnerGateState.loading);
    final result = await _getRoles();
    if (isClosed) return;
    if (result.isFailure) {
      emit(PharmacyOwnerGateState.failure);
      return;
    }
    emit(
      (result.dataOrNull ?? const []).contains('pharmacy_owner')
          ? PharmacyOwnerGateState.allowed
          : PharmacyOwnerGateState.denied,
    );
  }
}
