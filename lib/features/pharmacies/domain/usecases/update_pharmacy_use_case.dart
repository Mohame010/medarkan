import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_input.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_repository.dart';

class UpdatePharmacyUseCase {
  const UpdatePharmacyUseCase(this._repository);
  final PharmacyRepository _repository;
  Future<ApiResult<void>> call(String pharmacyId, PharmacyInput input) =>
      _repository.update(pharmacyId, input);
}
