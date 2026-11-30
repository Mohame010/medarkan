import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/lookups/domain/entities/university.dart';
import 'package:medarkan/features/lookups/domain/repositories/lookup_repository.dart';

class GetUniversitiesUseCase {
  const GetUniversitiesUseCase(this._repository);

  final LookupRepository _repository;

  Future<ApiResult<List<University>>> call() => _repository.getUniversities();
}
