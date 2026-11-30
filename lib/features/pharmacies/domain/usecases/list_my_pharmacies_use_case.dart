import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_repository.dart';

class ListMyPharmaciesUseCase {
  const ListMyPharmaciesUseCase(this._repository);
  final PharmacyRepository _repository;
  Future<ApiResult<List<Pharmacy>>> call() => _repository.listMine();
}
