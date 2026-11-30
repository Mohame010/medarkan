import 'dart:io';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/features/home/domain/entities/user_profile.dart';
import 'package:medarkan/features/home/domain/repositories/profile_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({required SupabaseClient supabaseClient})
    : _supabase = supabaseClient;

  final SupabaseClient _supabase;

  @override
  Future<ApiResult<UserProfile>> getMyProfile() async {
    try {
      final uid = _supabase.auth.currentUser?.id;
      if (uid == null) {
        return const ApiResult.failure(
          AuthFailure(message: 'User is not authenticated'),
        );
      }

      final data = await _supabase
          .from('profiles')
          .select('id, full_name, verification_status')
          .eq('id', uid)
          .single();

      final profile = UserProfile(
        id: data['id'] as String,
        fullName: (data['full_name'] as String?) ?? '',
        verificationStatus:
            (data['verification_status'] as String?) ?? 'unverified',
      );

      return ApiResult.success(profile);
    } on PostgrestException catch (e) {
      AppLogger.warning('Fetch profile failed: ${e.message}');
      return ApiResult.failure(ServerFailure(message: e.message, code: e.code));
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on fetch profile', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error('Unexpected error on fetch profile', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }
}
