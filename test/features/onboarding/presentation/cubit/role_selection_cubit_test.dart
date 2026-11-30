import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/onboarding/domain/entities/user_role.dart';
import 'package:medarkan/features/onboarding/presentation/cubit/role_selection_cubit.dart';
import 'package:medarkan/features/onboarding/presentation/cubit/role_selection_state.dart';

void main() {
  group('RoleSelectionCubit', () {
    test('initial state has null selectedRole and no validation error', () {
      final cubit = RoleSelectionCubit();
      expect(cubit.state, equals(const RoleSelectionState()));
      expect(cubit.state.isRoleSelected, isFalse);
      cubit.close();
    });

    blocTest<RoleSelectionCubit, RoleSelectionState>(
      'selectRole updates selectedRole and clears validation error',
      build: () => RoleSelectionCubit(),
      act: (cubit) => cubit.selectRole(UserRole.pharmacist),
      expect: () => [
        const RoleSelectionState(
          selectedRole: UserRole.pharmacist,
          hasValidationError: false,
        ),
      ],
    );

    blocTest<RoleSelectionCubit, RoleSelectionState>(
      'validateAndProceed emits validation error when role is not selected',
      build: () => RoleSelectionCubit(),
      act: (cubit) {
        final result = cubit.validateAndProceed();
        expect(result, isFalse);
      },
      expect: () => [const RoleSelectionState(hasValidationError: true)],
    );

    test('validateAndProceed returns true when role is selected', () {
      final cubit = RoleSelectionCubit();
      cubit.selectRole(UserRole.intern);
      final result = cubit.validateAndProceed();

      expect(result, isTrue);
      expect(cubit.state.hasValidationError, isFalse);
      cubit.close();
    });

    test('all four account roles can be selected', () {
      final cubit = RoleSelectionCubit();
      addTearDown(cubit.close);
      for (final role in UserRole.values) {
        cubit.selectRole(role);
        expect(cubit.state.selectedRole, role);
        expect(cubit.validateAndProceed(), isTrue);
      }
      expect(UserRole.values, hasLength(4));
    });
  });
}
