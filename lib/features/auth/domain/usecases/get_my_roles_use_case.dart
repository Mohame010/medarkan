import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';

class GetMyRolesUseCase {
  const GetMyRolesUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<List<String>>> call() => _repository.fetchMyRoles();
}
