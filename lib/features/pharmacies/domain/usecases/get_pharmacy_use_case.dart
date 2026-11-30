import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_repository.dart';

class GetPharmacyUseCase {
  const GetPharmacyUseCase(this._repository);
  final PharmacyRepository _repository;
  Future<ApiResult<Pharmacy?>> call(String pharmacyId) =>
      _repository.getById(pharmacyId);
}
