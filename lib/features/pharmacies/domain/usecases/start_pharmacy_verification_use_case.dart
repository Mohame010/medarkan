import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_verification.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_repository.dart';

class StartPharmacyVerificationUseCase {
  const StartPharmacyVerificationUseCase(this._repository);
  final PharmacyRepository _repository;

  Future<ApiResult<PharmacyVerificationSession>> call({
    required String pharmacyId,
    required PharmacyApplicantRelation relation,
    required PharmacyApplicantIdType idType,
    required String applicantFullName,
    required bool consent,
    bool renew = false,
  }) => _repository.startVerification(
    pharmacyId: pharmacyId,
    relation: relation,
    idType: idType,
    applicantFullName: applicantFullName,
    consent: consent,
    renew: renew,
  );
}
