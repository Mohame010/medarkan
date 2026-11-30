import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_verification.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_repository.dart';

class GetPharmacyRequestUseCase {
  const GetPharmacyRequestUseCase(this._repository);
  final PharmacyRepository _repository;
  Future<ApiResult<PharmacyVerificationRequest?>> call(String pharmacyId) =>
      _repository.getLatestRequest(pharmacyId);
}
