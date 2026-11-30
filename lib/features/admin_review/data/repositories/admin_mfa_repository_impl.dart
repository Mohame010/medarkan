import 'dart:io';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_mfa_preparation.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_mfa_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminMfaRepositoryImpl implements AdminMfaRepository {
  AdminMfaRepositoryImpl({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  @override
  Future<ApiResult<AdminMfaPreparation>> prepare() async {
    try {
      final factors = await _client.auth.mfa.listFactors();
      final verified = factors.totp.firstOrNull;
      if (verified != null) {
        return ApiResult.success(
          AdminMfaPreparation(factorId: verified.id, isEnrollment: false),
        );
      }

      final unverified = factors.all.where(
        (factor) =>
            factor.factorType == FactorType.totp &&
            factor.status == FactorStatus.unverified,
      );

      for (final factor in unverified) {
        try {
          await _client.auth.mfa.unenroll(factor.id);
        } on AuthException {
          AppLogger.warning('Stale MFA factor cleanup failed', tag: 'AdminMfa');
        }
      }

      final enrolled = await _client.auth.mfa.enroll(
        factorType: FactorType.totp,
        issuer: 'MedArkan',
        friendlyName: 'MedArkan admin',
      );
      return ApiResult.success(
        AdminMfaPreparation(
          factorId: enrolled.id,
          isEnrollment: true,
          secret: enrolled.totp!.secret,
        ),
      );
    } on AuthException catch (error) {
      AppLogger.error('MFA preparation auth error', tag: 'AdminMfa');
      return ApiResult.failure(_authFailure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'network'));
    } catch (_) {
      AppLogger.error('MFA preparation failed', tag: 'AdminMfa');
      return const ApiResult.failure(AuthFailure(message: 'unknown'));
    }
  }

  @override
  Future<ApiResult<void>> verify({
    required String factorId,
    required String code,
  }) async {
    try {
      await _client.auth.mfa.challengeAndVerify(factorId: factorId, code: code);
      return const ApiResult.success(null);
    } on AuthException catch (error) {
      AppLogger.error('MFA verification auth error', tag: 'AdminMfa');
      return ApiResult.failure(_authFailure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'network'));
    } catch (_) {
      AppLogger.error('MFA verification failed', tag: 'AdminMfa');
      return const ApiResult.failure(AuthFailure(message: 'unknown'));
    }
  }

  @override
  Future<ApiResult<void>> cleanup(String factorId) async {
    try {
      await _client.auth.mfa.unenroll(factorId);
      return const ApiResult.success(null);
    } catch (_) {
      AppLogger.warning('MFA enrollment cleanup failed', tag: 'AdminMfa');
      return const ApiResult.failure(AuthFailure(message: 'cleanup_failed'));
    }
  }

  @override
  Future<ApiResult<void>> refreshSession() async {
    try {
      await _client.auth.refreshSession();
      return const ApiResult.success(null);
    } on AuthException catch (error) {
      AppLogger.error('Admin session refresh auth error', tag: 'AdminMfa');
      return ApiResult.failure(_authFailure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'network'));
    } catch (_) {
      AppLogger.error('Admin session refresh failed', tag: 'AdminMfa');
      return const ApiResult.failure(AuthFailure(message: 'unknown'));
    }
  }

  static Failure _authFailure(AuthException error) {
    final code = switch (error.code) {
      'over_request_rate_limit' || 'over_email_send_rate_limit' => 'rate_limit',
      'mfa_challenge_expired' ||
      'mfa_verification_failed' ||
      'invalid_grant' => 'invalid_code',
      _ => 'mfa_failed',
    };
    return AuthFailure(message: code, code: code);
  }
}
