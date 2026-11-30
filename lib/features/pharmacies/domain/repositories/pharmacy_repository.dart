import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_input.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_verification.dart';

abstract interface class PharmacyRepository {
  Future<ApiResult<List<Pharmacy>>> listMine();
  Future<ApiResult<Pharmacy?>> getById(String pharmacyId);
  Future<ApiResult<PharmacyVerificationRequest?>> getLatestRequest(
    String pharmacyId,
  );
  Future<ApiResult<String>> add(PharmacyInput input);
  Future<ApiResult<void>> update(String pharmacyId, PharmacyInput input);
  Future<ApiResult<void>> setLocation({
    required String pharmacyId,
    required double latitude,
    required double longitude,
  });
  Future<ApiResult<PharmacyVerificationSession>> startVerification({
    required String pharmacyId,
    required PharmacyApplicantRelation relation,
    required PharmacyApplicantIdType idType,
    required String applicantFullName,
    required bool consent,
    required bool renew,
  });
  Future<ApiResult<void>> uploadEvidence({
    required String uploadBatchId,
    required PharmacyEvidenceSlot slot,
    required String filePath,
  });
  Future<ApiResult<void>> submitVerification(String requestId);
}
