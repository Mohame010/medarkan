import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/lookups/domain/entities/syndicate_branch.dart';
import 'package:medarkan/features/lookups/domain/repositories/lookup_repository.dart';

class GetSyndicateBranchesUseCase {
  const GetSyndicateBranchesUseCase(this._repository);

  final LookupRepository _repository;

  Future<ApiResult<List<SyndicateBranch>>> call() =>
      _repository.getSyndicateBranches();
}
