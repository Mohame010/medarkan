import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/auth/domain/entities/otp_target.dart';
import 'package:medarkan/features/auth/domain/usecases/send_email_otp_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/send_phone_otp_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/verify_email_otp_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/verify_phone_otp_use_case.dart';
import 'package:medarkan/features/auth/presentation/cubit/otp_verification_state.dart';
import 'package:medarkan/features/registration/domain/usecases/clear_registration_draft_use_case.dart';
import 'package:medarkan/features/registration/domain/usecases/submit_registration_draft_use_case.dart';

class OtpVerificationCubit extends Cubit<OtpVerificationState> {
  OtpVerificationCubit({
    required this.target,
    required VerifyPhoneOtpUseCase verifyPhoneOtpUseCase,
    required VerifyEmailOtpUseCase verifyEmailOtpUseCase,
    required SendPhoneOtpUseCase sendPhoneOtpUseCase,
    required SendEmailOtpUseCase sendEmailOtpUseCase,
    required SubmitRegistrationDraftUseCase submitRegistrationDraftUseCase,
    required ClearRegistrationDraftUseCase clearRegistrationDraftUseCase,
  }) : _verifyPhoneOtpUseCase = verifyPhoneOtpUseCase,
       _verifyEmailOtpUseCase = verifyEmailOtpUseCase,
       _sendPhoneOtpUseCase = sendPhoneOtpUseCase,
       _sendEmailOtpUseCase = sendEmailOtpUseCase,
       _submitRegistrationDraftUseCase = submitRegistrationDraftUseCase,
       _clearRegistrationDraftUseCase = clearRegistrationDraftUseCase,
       super(const OtpVerificationState()) {
    _startCountdown();
  }

  final OtpTarget target;
  final VerifyPhoneOtpUseCase _verifyPhoneOtpUseCase;
  final VerifyEmailOtpUseCase _verifyEmailOtpUseCase;
  final SendPhoneOtpUseCase _sendPhoneOtpUseCase;
  final SendEmailOtpUseCase _sendEmailOtpUseCase;
  final SubmitRegistrationDraftUseCase _submitRegistrationDraftUseCase;
  final ClearRegistrationDraftUseCase _clearRegistrationDraftUseCase;

  Timer? _timer;
  DateTime? _resendAvailableAt;
  String? _lastVerificationAttempt;

  void _startCountdown({int seconds = 60}) {
    _timer?.cancel();
    _resendAvailableAt = DateTime.now().add(Duration(seconds: seconds));
    emit(state.copyWith(resendCountdownSeconds: seconds, canResend: false));

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (isClosed) return;
      if (_resendAvailableAt == null) return;

      final remaining = _resendAvailableAt!
          .difference(DateTime.now())
          .inSeconds;
      if (remaining <= 0) {
        _timer?.cancel();
        emit(state.copyWith(resendCountdownSeconds: 0, canResend: true));
      } else {
        emit(
          state.copyWith(resendCountdownSeconds: remaining, canResend: false),
        );
      }
    });
  }

  Future<void> verifyOtp(String code) async {
    if (state.status == OtpVerificationStatus.verifying) {
      AppLogger.warning(
        'Duplicate OTP verification ignored: already verifying '
        'target=${_maskedTarget()}',
        tag: 'AuthOtp',
      );
      return;
    }

    final sanitized = code.trim();
    if (sanitized.length != 6) {
      AppLogger.warning(
        'OTP verification rejected locally: invalid length=${sanitized.length} '
        'target=${_maskedTarget()}',
        tag: 'AuthOtp',
      );
      emit(
        state.copyWith(
          status: OtpVerificationStatus.failure,
          failure: () => const InvalidOrExpiredOtpFailure(),
        ),
      );
      return;
    }

    if (_lastVerificationAttempt == sanitized) {
      AppLogger.warning(
        'Duplicate OTP verification ignored: same code was already submitted '
        'target=${_maskedTarget()}',
        tag: 'AuthOtp',
      );
      return;
    }
    _lastVerificationAttempt = sanitized;
    AppLogger.info(
      'OTP verification started: target=${_maskedTarget()}, '
      'tokenLength=${sanitized.length}',
      tag: 'AuthOtp',
    );

    emit(
      state.copyWith(
        status: OtpVerificationStatus.verifying,
        failure: () => null,
      ),
    );

    final result = switch (target) {
      PhoneTarget(:final destination) => await _verifyPhoneOtpUseCase(
        phone: destination,
        token: sanitized,
      ),
      EmailTarget(:final destination) => await _verifyEmailOtpUseCase(
        email: destination,
        token: sanitized,
      ),
    };

    if (isClosed) return;

    if (result.isSuccess) {
      AppLogger.info(
        'OTP use case succeeded: target=${_maskedTarget()}',
        tag: 'AuthOtp',
      );
      final draftResult = await _submitRegistrationDraftUseCase();
      if (isClosed) return;

      if (draftResult.isSuccess) {
        emit(
          state.copyWith(
            status: OtpVerificationStatus.success,
            failure: () => null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: OtpVerificationStatus.failure,
            failure: () => draftResult.failureOrNull,
          ),
        );
      }
    } else {
      AppLogger.warning(
        'OTP use case failed: target=${_maskedTarget()}, '
        'failure=${result.failureOrNull?.runtimeType}, '
        'code=${result.failureOrNull?.code}, '
        'message=${result.failureOrNull?.message}',
        tag: 'AuthOtp',
      );
      emit(
        state.copyWith(
          status: OtpVerificationStatus.failure,
          failure: () => result.failureOrNull,
        ),
      );
    }
  }

  Future<void> resendOtp() async {
    if (!state.canResend) return;

    emit(
      state.copyWith(
        status: OtpVerificationStatus.resending,
        failure: () => null,
      ),
    );

    final result = switch (target) {
      PhoneTarget(:final destination) => await _sendPhoneOtpUseCase(
        phone: destination,
        shouldCreateUser: false,
        isResend: true,
      ),
      EmailTarget(:final destination) => await _sendEmailOtpUseCase(
        email: destination,
      ),
    };

    if (isClosed) return;

    if (result.isSuccess) {
      _lastVerificationAttempt = null;
      AppLogger.info(
        'OTP resend succeeded; duplicate guard reset: target=${_maskedTarget()}',
        tag: 'AuthOtp',
      );
      emit(
        state.copyWith(
          status: OtpVerificationStatus.initial,
          failure: () => null,
        ),
      );
      _startCountdown();
    } else {
      final failure = result.failureOrNull!;
      final retryAfterSeconds = switch (failure) {
        RateLimitFailure(:final retryAfterSeconds) => retryAfterSeconds,
        _ => null,
      };
      emit(
        state.copyWith(
          status: OtpVerificationStatus.failure,
          resendCountdownSeconds:
              retryAfterSeconds ?? state.resendCountdownSeconds,
          canResend: retryAfterSeconds == null,
          failure: () => failure,
        ),
      );
      if (retryAfterSeconds != null) {
        _startCountdown(seconds: retryAfterSeconds);
      }
    }
  }

  void cancelRegistrationDraft() {
    _clearRegistrationDraftUseCase();
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  String _maskedTarget() {
    final destination = target.destination;
    if (destination.length <= 4) return '****';
    return '${destination.substring(0, 4)}***${destination.substring(destination.length - 2)}';
  }
}
