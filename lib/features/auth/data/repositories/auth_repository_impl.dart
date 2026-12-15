import 'dart:io';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:medarkan/features/auth/data/datasources/otp_request_limiter.dart';
import 'package:medarkan/features/auth/data/models/auth_user_model.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/domain/entities/otp_availability.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required AuthRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<ApiResult<OtpAvailability>> otpAvailability() async {
    try {
      final (whatsApp, email) = await _remoteDataSource.otpAvailability();
      return ApiResult.success(
        OtpAvailability(whatsApp: whatsApp, email: email),
      );
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on otpAvailability', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(
        'Unexpected error on otpAvailability',
        tag: 'AuthRepository',
        error: e,
        stackTrace: st,
      );
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<AuthUser>> signInWithPassword({
    required String identifier,
    required String password,
  }) async {
    try {
      final user = await _remoteDataSource.signInWithPassword(
        identifier,
        password,
      );
      return ApiResult.success(AuthUserModel.fromSupabase(user));
    } on AuthException {
      return const ApiResult.failure(
        AuthFailure(
          message: 'Invalid phone or email and password',
          code: 'invalid_credentials',
        ),
      );
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on signInWithPassword', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(
        'Unexpected error on signInWithPassword',
        tag: 'AuthRepository',
        error: e,
        stackTrace: st,
      );
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<void>> updatePassword(String password) async {
    try {
      await _remoteDataSource.updatePassword(password);
      return const ApiResult.success(null);
    } on AuthException catch (e) {
      AppLogger.warning('Password update failed', error: e);
      return const ApiResult.failure(
        AuthFailure(
          message: 'Password update failed',
          code: 'password_update_failed',
        ),
      );
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on updatePassword', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(
        'Unexpected error on updatePassword',
        tag: 'AuthRepository',
        error: e,
        stackTrace: st,
      );
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<AuthUser>> createWithoutOtp({
    required String phone,
    required String password,
    String? email,
  }) async {
    try {
      final user = await _remoteDataSource.createWithoutOtp(
        phone,
        password,
        email,
      );
      return ApiResult.success(AuthUserModel.fromSupabase(user));
    } on AuthException catch (error) {
      AppLogger.warning(
        'createWithoutOtp failed: code=${error.code}',
        error: error,
      );
      return ApiResult.failure(
        AuthFailure(
          message: 'Registration failed',
          code: error.code ?? 'registration_failed',
        ),
      );
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on createWithoutOtp', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(
        'Unexpected error on createWithoutOtp',
        tag: 'AuthRepository',
        error: e,
        stackTrace: st,
      );
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<void>> sendPhoneOtp({
    required String phone,
    required bool shouldCreateUser,
    bool isResend = false,
  }) async {
    try {
      await _remoteDataSource.sendPhoneOtp(
        phone,
        shouldCreateUser: shouldCreateUser,
        isResend: isResend,
      );
      return const ApiResult.success(null);
    } on OtpRateLimitException catch (e) {
      return ApiResult.failure(
        RateLimitFailure(retryAfterSeconds: e.retryAfterSeconds),
      );
    } on OtpDeliveryUnavailableException catch (e) {
      return ApiResult.failure(
        e.channel == 'email'
            ? const EmailSendFailure()
            : const SmsSendFailure(),
      );
    } on AuthException catch (e) {
      if (e.statusCode == '500') {
        AppLogger.warning('SMS provider is unavailable', error: e);
        return const ApiResult.failure(SmsSendFailure());
      }
      final failure = _mapAuthException(e);
      AppLogger.warning('Send phone OTP failed', error: e);
      return ApiResult.failure(failure);
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on send phone OTP', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error('Unexpected error on send phone OTP', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<AuthUser>> verifyPhoneOtp({
    required String phone,
    required String token,
  }) async {
    try {
      final user = await _remoteDataSource.verifyPhoneOtp(
        phone: phone,
        token: token,
      );
      AppLogger.info(
        'OTP verification succeeded: phone=${_maskPhone(phone)}',
        tag: 'AuthOtp',
      );
      return ApiResult.success(AuthUserModel.fromSupabase(user));
    } on AuthException catch (e) {
      AppLogger.warning(
        'OTP verification AuthException: phone=${_maskPhone(phone)}, '
        'code=${e.code}, statusCode=${e.statusCode}, message=${e.message}',
        tag: 'AuthOtp',
        error: e,
      );
      final failure = _mapAuthException(e);
      AppLogger.warning('Verify phone OTP failed', error: e);
      return ApiResult.failure(failure);
    } on SocketException catch (e) {
      AppLogger.warning(
        'OTP verification network failure: phone=${_maskPhone(phone)}',
        tag: 'AuthOtp',
        error: e,
      );
      AppLogger.warning('Network failure on verify phone OTP', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error(
        'OTP verification unexpected failure: phone=${_maskPhone(phone)}',
        tag: 'AuthOtp',
        error: e,
      );
      AppLogger.error('Unexpected error on verify phone OTP', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<void>> sendEmailOtp({required String email}) async {
    try {
      await _remoteDataSource.sendEmailOtp(email);
      return const ApiResult.success(null);
    } on OtpRateLimitException catch (e) {
      return ApiResult.failure(
        RateLimitFailure(retryAfterSeconds: e.retryAfterSeconds),
      );
    } on OtpDeliveryUnavailableException {
      return const ApiResult.failure(EmailSendFailure());
    } on AuthException catch (e) {
      final failure = _mapAuthException(e);
      AppLogger.warning('Send email OTP failed', error: e);
      return ApiResult.failure(failure);
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on send email OTP', error: e);
      return const ApiResult.failure(NetworkFailure());
    } on FunctionsFetchException catch (e) {
      AppLogger.warning('Network failure invoking email OTP', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error('Unexpected error on send email OTP', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<void>> sendRegistrationEmailOtp({
    required String email,
  }) async {
    try {
      await _remoteDataSource.sendRegistrationEmailOtp(email);
      return const ApiResult.success(null);
    } on OtpRateLimitException catch (e) {
      return ApiResult.failure(
        RateLimitFailure(retryAfterSeconds: e.retryAfterSeconds),
      );
    } on AuthException catch (e) {
      final failure = _mapAuthException(e);
      AppLogger.warning('Send registration email OTP failed', error: e);
      return ApiResult.failure(failure);
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on registration email OTP', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error('Unexpected registration email OTP error', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<bool>> isEmailRegistered({required String email}) async {
    try {
      return ApiResult.success(
        await _remoteDataSource.isEmailRegistered(email),
      );
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on is email registered', error: e);
      return const ApiResult.failure(NetworkFailure());
    } on PostgrestException catch (e) {
      return ApiResult.failure(ServerFailure(message: e.message, code: e.code));
    } catch (e) {
      AppLogger.error('Unexpected email registration check error', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<void>> updateCurrentUserEmail({
    required String email,
  }) async {
    try {
      await _remoteDataSource.updateCurrentUserEmail(email);
      return const ApiResult.success(null);
    } on AuthException catch (e) {
      return ApiResult.failure(_mapAuthException(e));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<AuthUser>> verifyEmailOtp({
    required String email,
    required String token,
  }) async {
    try {
      final user = await _remoteDataSource.verifyEmailOtp(
        email: email,
        token: token,
      );
      return ApiResult.success(AuthUserModel.fromSupabase(user));
    } on AuthException catch (e) {
      final failure = _mapAuthException(e);
      AppLogger.warning('Verify email OTP failed', error: e);
      return ApiResult.failure(failure);
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on verify email OTP', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error('Unexpected error on verify email OTP', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<void>> signOut() async {
    try {
      await _remoteDataSource.signOut();
      return const ApiResult.success(null);
    } on AuthException catch (e) {
      final failure = _mapAuthException(e);
      AppLogger.warning('Sign out failed', error: e);
      return ApiResult.failure(failure);
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on sign out', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error('Unexpected error on sign out', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Stream<AuthUser?> observeAuthState() {
    return _remoteDataSource.authStateChanges.map((authState) {
      final user = authState.session?.user;
      return user != null ? AuthUserModel.fromSupabase(user) : null;
    });
  }

  @override
  AuthUser? get currentUser {
    final user = _remoteDataSource.currentUser;
    return user != null ? AuthUserModel.fromSupabase(user) : null;
  }

  @override
  Future<ApiResult<List<String>>> fetchMyRoles() async {
    try {
      final roles = await _remoteDataSource.fetchMyRoles();
      return ApiResult.success(roles);
    } on PostgrestException catch (e) {
      AppLogger.warning('Fetch my roles failed', error: e);
      return ApiResult.failure(ServerFailure(message: e.message, code: e.code));
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on fetch my roles', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error('Unexpected error on fetch my roles', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  Failure _mapAuthException(AuthException e) {
    if (e is AuthRetryableFetchException) {
      return const NetworkFailure();
    }
    return switch (e.code) {
      'otp_expired' ||
      'bad_jwt' ||
      'invalid_grant' => const InvalidOrExpiredOtpFailure(),
      'over_sms_send_rate_limit' ||
      'over_email_send_rate_limit' ||
      'over_request_rate_limit' => const RateLimitFailure(),
      'sms_send_failed' => const SmsSendFailure(),
      'otp_disabled' || 'user_not_found' => const AccountNotFoundFailure(),
      'validation_failed' => ValidationFailure(
        message: e.message,
        code: e.code,
      ),
      _ => UnknownFailure(message: e.message, code: e.code),
    };
  }

  String _maskPhone(String phone) {
    if (phone.length <= 4) return '****';
    return '${phone.substring(0, 4)}***${phone.substring(phone.length - 2)}';
  }
}
