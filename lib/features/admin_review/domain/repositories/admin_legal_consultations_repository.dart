import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_legal_consultation.dart';

abstract interface class AdminLegalConsultationsRepository {
  Future<ApiResult<List<AdminLegalConsultation>>> listRequests({
    String? status,
    int limit = 20,
    String? afterCreatedAt,
    String? afterId,
  });

  Future<ApiResult<List<AdminLegalProposal>>> listProposals(String requestId);

  Future<ApiResult<void>> acceptRequest(String requestId);

  Future<ApiResult<void>> completeRequest(String requestId);
}
