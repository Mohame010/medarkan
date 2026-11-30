import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/registration/domain/entities/registration_draft.dart';

abstract interface class RegistrationRepository {
  Future<ApiResult<bool>> isPhoneRegistered(String phone);
  Future<ApiResult<void>> registerPractitioner(PractitionerDraft draft);
  Future<ApiResult<void>> registerPharmacyOwner(PharmacyOwnerDraft draft);
  Future<ApiResult<void>> registerLegalConsultant(LegalConsultantDraft draft);
}
