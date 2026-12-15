import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/career_consultations/domain/entities/career_consultation.dart';

abstract interface class CareerConsultationRepository {
  Future<ApiResult<List<CareerConsultation>>> listMine();
  Future<ApiResult<List<CareerConsultation>>> listAdmin();
  Future<ApiResult<List<String>>> myRoles();
  Future<ApiResult<String>> create(
    String role,
    String title,
    String description,
  );
  Future<ApiResult<void>> update(
    String id,
    String status,
    String? message,
    String? completionMethod,
  );
  Future<ApiResult<void>> rate(String id, int stars, String? review);
}
