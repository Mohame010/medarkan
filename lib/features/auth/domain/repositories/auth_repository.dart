import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/domain/entities/otp_availability.dart';

abstract interface class AuthRepository {
  Future<ApiResult<OtpAvailability>> otpAvailability();
  Future<ApiResult<AuthUser>> signInWithPassword({
    required String identifier,
    required String password,
  });
  Future<ApiResult<void>> updatePassword(String password);
  Future<ApiResult<AuthUser>> createWithoutOtp({
    required String phone,
    required String password,
    String? email,
  });
  Future<ApiResult<void>> sendPhoneOtp({
    required String phone,
    required bool shouldCreateUser,
    bool isResend = false,
  });
  Future<ApiResult<AuthUser>> verifyPhoneOtp({
    required String phone,
    required String token,
  });
  Future<ApiResult<void>> sendEmailOtp({required String email});
  Future<ApiResult<void>> sendRegistrationEmailOtp({required String email});
  Future<ApiResult<bool>> isEmailRegistered({required String email});
  Future<ApiResult<void>> updateCurrentUserEmail({required String email});
  Future<ApiResult<AuthUser>> verifyEmailOtp({
    required String email,
    required String token,
  });
  Future<ApiResult<void>> signOut();
  Stream<AuthUser?> observeAuthState();
  AuthUser? get currentUser;
  Future<ApiResult<List<String>>> fetchMyRoles();
}
