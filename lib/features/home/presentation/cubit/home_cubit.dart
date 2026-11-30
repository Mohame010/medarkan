import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/get_my_roles_use_case.dart';
import 'package:medarkan/features/home/domain/usecases/get_my_profile_use_case.dart';
import 'package:medarkan/features/home/presentation/cubit/home_state.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/list_my_pharmacies_use_case.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required GetMyProfileUseCase getMyProfileUseCase,
    required SignOutUseCase signOutUseCase,
    required GetMyRolesUseCase getMyRolesUseCase,
    required ListMyPharmaciesUseCase listPharmaciesUseCase,
  }) : _getMyProfileUseCase = getMyProfileUseCase,
       _signOutUseCase = signOutUseCase,
       _getMyRolesUseCase = getMyRolesUseCase,
       _listPharmaciesUseCase = listPharmaciesUseCase,
       super(const HomeState()) {
    loadProfile();
  }

  final GetMyProfileUseCase _getMyProfileUseCase;
  final SignOutUseCase _signOutUseCase;
  final GetMyRolesUseCase _getMyRolesUseCase;
  final ListMyPharmaciesUseCase _listPharmaciesUseCase;

  Future<void> loadProfile() async {
    emit(state.copyWith(status: HomeStatus.loading));

    final profileResult = await _getMyProfileUseCase();
    final rolesResult = await _getMyRolesUseCase();
    if (isClosed) return;

    if (profileResult.isSuccess && rolesResult.isSuccess) {
      final roles = rolesResult.dataOrNull ?? const <String>[];
      final pharmaciesResult = roles.contains('pharmacy_owner')
          ? await _listPharmaciesUseCase()
          : null;
      if (isClosed) return;
      if (pharmaciesResult?.isFailure == true) {
        emit(
          state.copyWith(
            status: HomeStatus.error,
            errorMessage: () =>
                pharmaciesResult!.failureOrNull?.code ?? 'unknown',
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: HomeStatus.loaded,
          profile: () => profileResult.dataOrNull,
          roles: roles,
          pharmacies: pharmaciesResult?.dataOrNull ?? const [],
          errorMessage: () => null,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: HomeStatus.error,
          errorMessage: () =>
              profileResult.failureOrNull?.message ??
              rolesResult.failureOrNull?.message ??
              'Failed to load profile',
        ),
      );
    }
  }

  Future<void> signOut() async {
    await _signOutUseCase();
  }
}
