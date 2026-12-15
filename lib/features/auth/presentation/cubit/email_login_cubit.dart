import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/password_policy.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:medarkan/features/auth/presentation/cubit/email_login_state.dart';

class EmailLoginCubit extends Cubit<EmailLoginState> {
  EmailLoginCubit({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const EmailLoginInitial());

  final AuthRepository _authRepository;
  static final RegExp _emailRegex = RegExp(
    r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$',
  );

  Future<void> submitEmail(String rawEmail, String password) async {
    final trimmed = rawEmail.trim();
    if (!_emailRegex.hasMatch(trimmed)) {
      emit(const EmailLoginFailure(InvalidEmailFailure()));
      return;
    }
    if (!PasswordPolicy.isValid(password)) {
      emit(
        const EmailLoginFailure(
          AuthFailure(
            message: 'Invalid credentials',
            code: 'invalid_credentials',
          ),
        ),
      );
      return;
    }

    emit(const EmailLoginLoading());

    final result = await _authRepository.signInWithPassword(
      identifier: trimmed,
      password: password,
    );
    if (isClosed) return;

    if (result.isSuccess) {
      emit(const EmailLoginSuccess());
    } else {
      emit(EmailLoginFailure(result.failureOrNull!));
    }
  }
}
