import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/home/domain/entities/user_profile.dart';
import 'package:medarkan/features/home/domain/repositories/profile_repository.dart';

class GetMyProfileUseCase {
  const GetMyProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<ApiResult<UserProfile>> call() => _repository.getMyProfile();
}
