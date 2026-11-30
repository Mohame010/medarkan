import 'package:equatable/equatable.dart';
import 'package:medarkan/features/onboarding/domain/entities/user_role.dart';

final class RoleSelectionState extends Equatable {
  const RoleSelectionState({
    this.selectedRole,
    this.hasValidationError = false,
  });

  final UserRole? selectedRole;
  final bool hasValidationError;

  bool get isRoleSelected => selectedRole != null;

  RoleSelectionState copyWith({
    UserRole? Function()? selectedRole,
    bool? hasValidationError,
  }) {
    return RoleSelectionState(
      selectedRole: selectedRole != null ? selectedRole() : this.selectedRole,
      hasValidationError: hasValidationError ?? this.hasValidationError,
    );
  }

  @override
  List<Object?> get props => [selectedRole, hasValidationError];
}
