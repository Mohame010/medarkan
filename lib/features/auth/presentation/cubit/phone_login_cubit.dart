import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/utils/phone_normalizer.dart';
import 'package:medarkan/features/auth/domain/usecases/send_phone_otp_use_case.dart';
import 'package:medarkan/features/auth/presentation/cubit/phone_login_state.dart';

class PhoneLoginCubit extends Cubit<PhoneLoginState> {
  PhoneLoginCubit({required SendPhoneOtpUseCase sendPhoneOtpUseCase})
    : _sendPhoneOtpUseCase = sendPhoneOtpUseCase,
      super(const PhoneLoginInitial());

  final SendPhoneOtpUseCase _sendPhoneOtpUseCase;

  Future<void> submitPhone(String rawPhone) async {
    final normalizeResult = PhoneNormalizer.validateAndNormalize(rawPhone);
    if (normalizeResult.isFailure) {
      emit(PhoneLoginFailure(normalizeResult.failureOrNull!));
      return;
    }

    final normalized = normalizeResult.dataOrNull!;
    emit(const PhoneLoginLoading());

    final result = await _sendPhoneOtpUseCase(
      phone: normalized,
      shouldCreateUser: false,
    );
    if (isClosed) return;

    if (result.isSuccess) {
      emit(PhoneLoginSuccess(normalized));
    } else {
      emit(PhoneLoginFailure(result.failureOrNull!));
    }
  }
}
