import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_input.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_repository.dart';

class AddPharmacyUseCase {
  const AddPharmacyUseCase(this._repository);
  final PharmacyRepository _repository;
  Future<ApiResult<String>> call(PharmacyInput input) => _repository.add(input);
}
