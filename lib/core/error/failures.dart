import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure({required this.message, this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

final class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code, this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, code, statusCode];
}

final class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'Network connection failed',
    super.code,
  });
}

final class StorageFailure extends Failure {
  const StorageFailure({required super.message, super.code});
}

final class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code});
}

final class InvalidPhoneFailure extends Failure {
  const InvalidPhoneFailure({
    super.message = 'Invalid Egyptian phone number',
    super.code = 'invalid_phone',
  });
}

final class InvalidEmailFailure extends Failure {
  const InvalidEmailFailure({
    super.message = 'Invalid email address',
    super.code = 'invalid_email',
  });
}

final class InvalidOrExpiredOtpFailure extends Failure {
  const InvalidOrExpiredOtpFailure({
    super.message = 'Invalid or expired verification code',
    super.code = 'invalid_or_expired_otp',
  });
}

final class RateLimitFailure extends Failure {
  const RateLimitFailure({
    super.message = 'Too many requests. Please wait before retrying',
    super.code = 'rate_limit',
    this.retryAfterSeconds,
  });

  final int? retryAfterSeconds;

  @override
  List<Object?> get props => [...super.props, retryAfterSeconds];
}

final class SmsSendFailure extends Failure {
  const SmsSendFailure({
    super.message = 'Failed to deliver SMS verification code',
    super.code = 'sms_send_failed',
  });
}

final class EmailSendFailure extends Failure {
  const EmailSendFailure({
    super.message = 'Email verification is temporarily unavailable',
    super.code = 'email_service_unavailable',
  });
}

final class AccountNotFoundFailure extends Failure {
  const AccountNotFoundFailure({
    super.message = 'No account is registered with this phone number',
    super.code = 'account_not_found',
  });
}

final class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code});
}

final class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'An unexpected failure occurred',
    super.code,
  });
}

final class RegistrationFailure extends Failure {
  const RegistrationFailure({required super.message, required super.code});
}

final class LookupFailure extends Failure {
  const LookupFailure({required super.message, super.code});
}

final class VerificationFailure extends Failure {
  const VerificationFailure({required super.message, super.code});
}

final class NotificationFailure extends Failure {
  const NotificationFailure({required String code})
    : super(message: 'Notification operation failed', code: code);
}
