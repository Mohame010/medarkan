import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/lookups/domain/entities/bar_branch.dart';
import 'package:medarkan/features/lookups/domain/repositories/lookup_repository.dart';

class GetBarBranchesUseCase {
  const GetBarBranchesUseCase(this._repository);
  final LookupRepository _repository;
  Future<ApiResult<List<BarBranch>>> call() => _repository.getBarBranches();
}
