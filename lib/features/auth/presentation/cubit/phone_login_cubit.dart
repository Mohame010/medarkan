import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/utils/phone_normalizer.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:medarkan/core/utils/password_policy.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/auth/presentation/cubit/phone_login_state.dart';

class PhoneLoginCubit extends Cubit<PhoneLoginState> {
  PhoneLoginCubit({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const PhoneLoginInitial());

  final AuthRepository _authRepository;

  Future<void> submitPhone(String rawPhone, String password) async {
    final normalizeResult = PhoneNormalizer.validateAndNormalize(rawPhone);
    if (normalizeResult.isFailure) {
      emit(PhoneLoginFailure(normalizeResult.failureOrNull!));
      return;
    }

    final normalized = normalizeResult.dataOrNull!;
    if (!PasswordPolicy.isValid(password)) {
      emit(
        const PhoneLoginFailure(
          AuthFailure(
            message: 'Invalid credentials',
            code: 'invalid_credentials',
          ),
        ),
      );
      return;
    }
    emit(const PhoneLoginLoading());

    final result = await _authRepository.signInWithPassword(
      identifier: normalized,
      password: password,
    );
    if (isClosed) return;

    if (result.isSuccess) {
      emit(PhoneLoginSuccess(normalized));
    } else {
      emit(PhoneLoginFailure(result.failureOrNull!));
    }
  }
}
