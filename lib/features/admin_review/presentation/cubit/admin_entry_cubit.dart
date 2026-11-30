import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/admin_review/domain/usecases/get_admin_status_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_entry_state.dart';

class AdminEntryCubit extends Cubit<AdminEntryState> {
  AdminEntryCubit({required GetAdminStatusUseCase getStatus})
    : _getStatus = getStatus,
      super(const AdminEntryState());

  final GetAdminStatusUseCase _getStatus;

  Future<void> load() async {
    final result = await _getStatus();
    if (isClosed) return;
    emit(AdminEntryState(isAdmin: result.dataOrNull?.isAdmin ?? false));
  }
}
