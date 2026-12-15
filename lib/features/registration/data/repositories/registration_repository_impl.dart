import 'dart:io';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/features/registration/domain/entities/registration_draft.dart';
import 'package:medarkan/features/registration/domain/repositories/registration_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegistrationRepositoryImpl implements RegistrationRepository {
  RegistrationRepositoryImpl({required SupabaseClient supabaseClient})
    : _supabase = supabaseClient;

  final SupabaseClient _supabase;

  @override
  Future<ApiResult<bool>> isPhoneRegistered(String phone) async {
    try {
      final result = await _supabase.rpc<bool>(
        'is_phone_registered',
        params: {'p_phone': phone},
      );
      return ApiResult.success(result);
    } on PostgrestException catch (e) {
      AppLogger.warning('is_phone_registered RPC failed: ${e.message}');
      return ApiResult.failure(ServerFailure(message: e.message, code: e.code));
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on is_phone_registered', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(
        'Unexpected error on is_phone_registered',
        error: e,
        stackTrace: st,
      );
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<void>> registerPractitioner(PractitionerDraft draft) async {
    try {
      await _supabase.rpc<void>(
        'register_practitioner',
        params: {
          'p_role': draft.role.code,
          'p_full_name': draft.fullName,
          'p_governorate_id': draft.governorateId,
          'p_university_id': draft.universityId,
          'p_graduation_year': draft.graduationYear,
        },
      );
      return const ApiResult.success(null);
    } on PostgrestException catch (e) {
      AppLogger.warning('register_practitioner RPC failed: ${e.message}');
      return ApiResult.failure(
        RegistrationFailure(message: e.message, code: _extractErrorCode(e)),
      );
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on register_practitioner', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(
        'Unexpected error on register_practitioner',
        error: e,
        stackTrace: st,
      );
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<void>> registerPharmacyOwner(
    PharmacyOwnerDraft draft,
  ) async {
    try {
      await _supabase.rpc<void>(
        'register_pharmacy_owner',
        params: {
          'p_full_name': draft.fullName,
          'p_pharmacy_name': draft.pharmacyName,
          'p_license_holder_name': draft.licenseHolderName,
          'p_manager_name': draft.managerName,
          'p_license_number': draft.licenseNumber,
          'p_governorate_id': draft.governorateId,
          'p_address': draft.address,
        },
      );
      return const ApiResult.success(null);
    } on PostgrestException catch (e) {
      AppLogger.warning('register_pharmacy_owner RPC failed: ${e.message}');
      return ApiResult.failure(
        RegistrationFailure(message: e.message, code: _extractErrorCode(e)),
      );
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on register_pharmacy_owner', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(
        'Unexpected error on register_pharmacy_owner',
        error: e,
        stackTrace: st,
      );
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<void>> registerLegalConsultant(
    LegalConsultantDraft draft,
  ) async {
    try {
      await _supabase.rpc<void>(
        'register_legal_consultant',
        params: {
          'p_full_name': draft.fullName,
          'p_governorate_id': draft.governorateId,
          'p_bar_registration_number': draft.barRegistrationNumber,
          'p_bar_branch_id': draft.barBranchId,
          'p_bar_grade': draft.barGrade,
          'p_bar_first_registration_year': draft.barFirstRegistrationYear,
          'p_specialties': draft.specialties,
          'p_bio': draft.bio,
          'p_hourly_rate_piasters': draft.hourlyRatePiasters,
          'p_consent': draft.consent,
        },
      );
      return const ApiResult.success(null);
    } on PostgrestException catch (error) {
      AppLogger.warning('register_legal_consultant RPC failed');
      return ApiResult.failure(
        RegistrationFailure(
          message: _extractErrorCode(error),
          code: _extractErrorCode(error),
        ),
      );
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on register_legal_consultant', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(
        'Unexpected error on register_legal_consultant',
        error: e,
        stackTrace: st,
      );
      return const ApiResult.failure(UnknownFailure());
    }
  }

  String _extractErrorCode(PostgrestException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('already_registered')) return 'already_registered';
    if (msg.contains('invalid_role')) return 'invalid_role';
    if (msg.contains('unknown_reference')) return 'unknown_reference';
    if (msg.contains('invalid_year')) return 'invalid_year';
    if (msg.contains('invalid_name')) return 'invalid_name';
    if (msg.contains('invalid_pharmacy_name')) return 'invalid_pharmacy_name';
    if (msg.contains('invalid_license_number')) return 'invalid_license_number';
    if (msg.contains('invalid_bar_number')) return 'invalid_bar_number';
    if (msg.contains('invalid_bar_grade')) return 'invalid_bar_grade';
    if (msg.contains('invalid_specialties')) return 'invalid_specialties';
    if (msg.contains('invalid_bio')) return 'invalid_bio';
    if (msg.contains('contact_info_not_allowed')) {
      return 'contact_info_not_allowed';
    }
    if (msg.contains('invalid_rate')) return 'invalid_rate';
    if (msg.contains('consent_required')) return 'consent_required';
    if (msg.contains('wrong_role')) return 'wrong_role';
    if (msg.contains('invalid_address')) return 'invalid_address';
    if (msg.contains('unauthorized')) return 'unauthorized';
    if (msg.contains('profile_missing')) return 'profile_missing';
    return e.code ?? 'registration_failed';
  }
}
