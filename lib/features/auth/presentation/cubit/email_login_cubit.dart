import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/auth/domain/usecases/send_email_otp_use_case.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:medarkan/features/auth/presentation/cubit/email_login_state.dart';

class EmailLoginCubit extends Cubit<EmailLoginState> {
  EmailLoginCubit({
    required SendEmailOtpUseCase sendEmailOtpUseCase,
    AuthRepository? authRepository,
  })
    : _sendEmailOtpUseCase = sendEmailOtpUseCase,
      _authRepository = authRepository,
      super(const EmailLoginInitial());

  final SendEmailOtpUseCase _sendEmailOtpUseCase;
  final AuthRepository? _authRepository;
  static final RegExp _emailRegex = RegExp(
    r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$',
  );

  Future<void> submitEmail(String rawEmail) async {
    final trimmed = rawEmail.trim();
    if (!_emailRegex.hasMatch(trimmed)) {
      emit(const EmailLoginFailure(InvalidEmailFailure()));
      return;
    }

    emit(const EmailLoginLoading());

    if (_authRepository != null) {
      final registered = await _authRepository.isEmailRegistered(
        email: trimmed,
      );
      if (isClosed) return;
      if (registered.isFailure) {
        emit(EmailLoginFailure(registered.failureOrNull!));
        return;
      }
      if (!(registered.dataOrNull ?? false)) {
        emit(const EmailLoginFailure(AccountNotFoundFailure()));
        return;
      }
    }

    final result = await _sendEmailOtpUseCase(email: trimmed);
    if (isClosed) return;

    if (result.isSuccess) {
      emit(EmailLoginSuccess(trimmed));
    } else {
      emit(EmailLoginFailure(result.failureOrNull!));
    }
  }
}
