import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/admin_review/domain/usecases/get_admin_status_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_gate_state.dart';

class AdminGateCubit extends Cubit<AdminGateState> {
  AdminGateCubit({required GetAdminStatusUseCase getStatus})
    : _getStatus = getStatus,
      super(const AdminGateState.loading());

  final GetAdminStatusUseCase _getStatus;

  Future<void> load() async {
    emit(const AdminGateState.loading());
    final result = await _getStatus();
    if (isClosed) return;
    final status = result.dataOrNull;
    emit(
      status == null
          ? const AdminGateState.error()
          : AdminGateState(phase: AdminGatePhase.known, status: status),
    );
  }
}
