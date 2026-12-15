import 'package:medarkan/features/auth/data/datasources/otp_request_limiter.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class AuthRemoteDataSource {
  Future<(bool, bool)> otpAvailability();
  Future<User> signInWithPassword(String identifier, String password);
  Future<void> updatePassword(String password);
  Future<User> createWithoutOtp(String phone, String password, String? email);
  Future<void> sendPhoneOtp(
    String phone, {
    required bool shouldCreateUser,
    bool isResend = false,
  });
  Future<User> verifyPhoneOtp({required String phone, required String token});
  Future<void> sendEmailOtp(String email);
  Future<void> sendRegistrationEmailOtp(String email);
  Future<bool> isEmailRegistered(String email);
  Future<void> updateCurrentUserEmail(String email);
  Future<User> verifyEmailOtp({required String email, required String token});
  Future<void> signOut();
  Stream<AuthState> get authStateChanges;
  User? get currentUser;
  Future<List<String>> fetchMyRoles();
}

class SupabaseAuthRemoteDataSource implements AuthRemoteDataSource {
  SupabaseAuthRemoteDataSource({
    required OtpRequestLimiter otpRequestLimiter,
    SupabaseClient? client,
  }) : _otpRequestLimiter = otpRequestLimiter,
       _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  final OtpRequestLimiter _otpRequestLimiter;

  @override
  Future<(bool, bool)> otpAvailability() async {
    final rows = await _client
        .from('app_config')
        .select('key,value_en')
        .inFilter('key', ['otp_whatsapp_enabled', 'otp_email_enabled']);
    final values = {
      for (final row in rows) row['key'] as String: row['value_en'] == 'true',
    };
    return (
      values['otp_whatsapp_enabled'] ?? true,
      values['otp_email_enabled'] ?? true,
    );
  }

  @override
  Future<User> signInWithPassword(String identifier, String password) async {
    final response = identifier.contains('@')
        ? await _client.auth.signInWithPassword(
            email: identifier.trim().toLowerCase(),
            password: password,
          )
        : await _client.auth.signInWithPassword(
            phone: identifier.trim(),
            password: password,
          );
    final user = response.user;
    if (user == null) throw const AuthException('Invalid credentials');
    return user;
  }

  @override
  Future<void> updatePassword(String password) async {
    await _client.auth.updateUser(UserAttributes(password: password));
  }

  @override
  Future<User> createWithoutOtp(
    String phone,
    String password,
    String? email,
  ) async {
    final response = await _client.functions.invoke(
      'register-without-otp',
      body: {'phone': phone, 'password': password, 'email': email},
    );
    if (response.status != 200 ||
        response.data is! Map ||
        (response.data as Map)['success'] != true) {
      throw AuthException(
        'Registration failed',
        code: response.data is Map
            ? (response.data as Map)['error']?.toString()
            : 'registration_failed',
      );
    }
    final token = (response.data as Map)['refresh_token'];
    if (token is! String || token.isEmpty) {
      throw const AuthException('Registration returned no session');
    }
    final authResponse = await _client.auth.setSession(token);
    final user = authResponse.user;
    if (user == null) {
      throw const AuthException('Registration returned no user');
    }
    return user;
  }

  @override
  Future<void> sendPhoneOtp(
    String phone, {
    required bool shouldCreateUser,
    bool isResend = false,
  }) async {
    AppLogger.debug(
      'OTP send requested: phone=${_maskPhone(phone)}, '
      'shouldCreateUser=$shouldCreateUser',
      tag: 'AuthOtp',
    );
    final FunctionResponse response;
    try {
      response = await _client.functions.invoke(
        'sent-otp',
        body: {
          'phone': phone,
          'shouldCreateUser': shouldCreateUser,
          'action': isResend ? 'resend' : 'send',
        },
      );
    } on FunctionsHttpException catch (error) {
      _throwOtpFunctionFailure(error.status, error.details);
    }
    _throwIfOtpFunctionFailed(response);
  }

  @override
  Future<User> verifyPhoneOtp({
    required String phone,
    required String token,
  }) async {
    AppLogger.debug(
      'OTP verification requested: phone=${_maskPhone(phone)}, '
      'tokenLength=${token.length}',
      tag: 'AuthOtp',
    );
    final response = await _client.functions.invoke(
      'verify-otp',
      body: {'phone': phone, 'code': token},
    );
    _throwIfOtpFunctionFailed(response);
    final payload = response.data is Map
        ? Map<String, dynamic>.from(response.data as Map)
        : <String, dynamic>{};
    final session = payload['session'];
    if (session is! Map || session['refresh_token'] is! String) {
      throw const AuthException('OTP verification returned no session');
    }
    final authResponse = await _client.auth.setSession(
      session['refresh_token'] as String,
    );
    final user = authResponse.user ?? _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Verification succeeded but user is null');
    }
    return user;
  }

  void _throwIfOtpFunctionFailed(FunctionResponse response) {
    final payload = response.data is Map
        ? Map<String, dynamic>.from(response.data as Map)
        : <String, dynamic>{};
    if (response.status < 200 ||
        response.status >= 300 ||
        payload['success'] == false ||
        payload['error'] != null) {
      throw AuthException(
        payload['error']?.toString() ?? 'OTP function failed',
        statusCode: response.status.toString(),
        code: payload['code']?.toString() ?? payload['error']?.toString(),
      );
    }
  }

  Never _throwOtpFunctionFailure(int status, Object? details) {
    final payload = details is Map
        ? Map<String, dynamic>.from(details)
        : <String, dynamic>{};
    throw AuthException(
      payload['error']?.toString() ?? 'OTP function failed',
      statusCode: status.toString(),
      code: payload['code']?.toString() ?? payload['error']?.toString(),
    );
  }

  String _maskPhone(String phone) {
    if (phone.length <= 4) return '****';
    return '${phone.substring(0, 4)}***${phone.substring(phone.length - 2)}';
  }

  @override
  Future<void> sendEmailOtp(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    int? localRetryAfter;
    try {
      localRetryAfter = await _otpRequestLimiter.retryAfterSeconds(
        identifier: normalizedEmail,
        channel: 'email',
      );
    } catch (_) {
      // Local storage is only a UX optimization. The Edge Function owns the
      // authoritative reservation and cannot be bypassed by clearing the app.
    }
    if (localRetryAfter != null) {
      throw OtpRateLimitException(localRetryAfter);
    }

    final FunctionResponse response;
    try {
      response = await _client.functions.invoke(
        'send-email-otp',
        body: {'email': normalizedEmail},
      );
    } on FunctionsHttpException catch (error) {
      _throwEmailFunctionFailure(error.status, error.details);
    }
    final data = response.data;
    final payload = data is Map ? Map<String, dynamic>.from(data) : null;
    final status = payload?['status']?.toString();

    if (response.status == 429 || status == 'rate_limited') {
      final retryAfter = payload?['retry_after_seconds'];
      throw OtpRateLimitException(retryAfter is num ? retryAfter.ceil() : 60);
    }
    if (response.status == 503 || status == 'email_service_unavailable') {
      throw const OtpDeliveryUnavailableException('email');
    }
    if (response.status != 200 || status != 'sent') {
      throw AuthException(
        'Email OTP request failed',
        statusCode: response.status.toString(),
        code: status ?? 'email_otp_failed',
      );
    }

    try {
      await _otpRequestLimiter.recordSuccess(
        identifier: normalizedEmail,
        channel: 'email',
      );
    } catch (_) {
      // Never report failure after the server has successfully sent the OTP.
    }
  }

  @override
  Future<void> sendRegistrationEmailOtp(String email) async {
    // Use the same custom Edge Function/EmailJS path as email login. The
    // function calls Auth Admin generateLink, which creates the user when
    // needed, then sends the OTP through the configured email provider.
    await sendEmailOtp(email);
  }

  @override
  Future<bool> isEmailRegistered(String email) async {
    final result = await _client.rpc<bool>(
      'is_email_registered',
      params: {'p_email': email.trim().toLowerCase()},
    );
    return result;
  }

  @override
  Future<void> updateCurrentUserEmail(String email) async {
    await _client.auth.updateUser(
      UserAttributes(email: email.trim().toLowerCase()),
    );
  }

  Never _throwEmailFunctionFailure(int httpStatus, Object? details) {
    final payload = details is Map ? Map<String, dynamic>.from(details) : null;
    final status = payload?['status']?.toString();
    if (httpStatus == 429 || status == 'rate_limited') {
      final retryAfter = payload?['retry_after_seconds'];
      throw OtpRateLimitException(retryAfter is num ? retryAfter.ceil() : 60);
    }
    if (httpStatus == 503 || status == 'email_service_unavailable') {
      throw const OtpDeliveryUnavailableException('email');
    }
    throw AuthException(
      'Email OTP request failed',
      statusCode: httpStatus.toString(),
      code: status ?? 'email_otp_failed',
    );
  }

  @override
  Future<User> verifyEmailOtp({
    required String email,
    required String token,
  }) async {
    final response = await _client.auth.verifyOTP(
      email: email,
      token: token,
      type: OtpType.email,
    );
    final user = response.user;
    if (user == null) {
      throw const AuthException('Verification succeeded but user is null');
    }
    return user;
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  @override
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  @override
  User? get currentUser => _client.auth.currentUser;

  @override
  Future<List<String>> fetchMyRoles() async {
    final response = await _client.from('user_roles').select('role');
    final rows = response as List<dynamic>;
    return rows
        .map((r) => (r as Map<String, dynamic>)['role'] as String)
        .toList();
  }
}

final class OtpDeliveryUnavailableException implements Exception {
  const OtpDeliveryUnavailableException(this.channel);

  final String channel;
}
