import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/onboarding/domain/entities/user_role.dart';
import 'package:medarkan/features/onboarding/presentation/cubit/role_selection_state.dart';

class RoleSelectionCubit extends Cubit<RoleSelectionState> {
  RoleSelectionCubit() : super(const RoleSelectionState());

  void selectRole(UserRole role) {
    emit(state.copyWith(selectedRole: () => role, hasValidationError: false));
  }

  bool validateAndProceed() {
    if (!state.isRoleSelected) {
      emit(state.copyWith(hasValidationError: true));
      return false;
    }
    return true;
  }
}
