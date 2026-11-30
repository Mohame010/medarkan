import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/home/domain/entities/user_profile.dart';

abstract interface class ProfileRepository {
  Future<ApiResult<UserProfile>> getMyProfile();
}
