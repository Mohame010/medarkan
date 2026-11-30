import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/lookups/domain/repositories/lookup_repository.dart';

class GetGovernoratesUseCase {
  const GetGovernoratesUseCase(this._repository);

  final LookupRepository _repository;

  Future<ApiResult<List<Governorate>>> call() => _repository.getGovernorates();
}
