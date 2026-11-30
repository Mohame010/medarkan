import 'package:equatable/equatable.dart';
import 'package:medarkan/core/error/failures.dart';

enum OtpVerificationStatus { initial, verifying, success, failure, resending }

final class OtpVerificationState extends Equatable {
  const OtpVerificationState({
    this.status = OtpVerificationStatus.initial,
    this.resendCountdownSeconds = 60,
    this.canResend = false,
    this.failure,
  });

  final OtpVerificationStatus status;
  final int resendCountdownSeconds;
  final bool canResend;
  final Failure? failure;

  OtpVerificationState copyWith({
    OtpVerificationStatus? status,
    int? resendCountdownSeconds,
    bool? canResend,
    Failure? Function()? failure,
  }) {
    return OtpVerificationState(
      status: status ?? this.status,
      resendCountdownSeconds:
          resendCountdownSeconds ?? this.resendCountdownSeconds,
      canResend: canResend ?? this.canResend,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    resendCountdownSeconds,
    canResend,
    failure,
  ];
}
