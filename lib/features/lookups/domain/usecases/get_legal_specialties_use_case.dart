import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/lookups/domain/entities/legal_specialty.dart';
import 'package:medarkan/features/lookups/domain/repositories/lookup_repository.dart';

class GetLegalSpecialtiesUseCase {
  const GetLegalSpecialtiesUseCase(this._repository);
  final LookupRepository _repository;
  Future<ApiResult<List<LegalSpecialty>>> call() =>
      _repository.getLegalSpecialties();
}
