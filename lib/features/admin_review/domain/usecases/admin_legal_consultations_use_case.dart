import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_legal_consultation.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_legal_consultations_repository.dart';

class AdminLegalConsultationsUseCase {
  AdminLegalConsultationsUseCase(this._repo);

  final AdminLegalConsultationsRepository _repo;

  Future<ApiResult<List<AdminLegalConsultation>>> listRequests({
    String? status,
    int limit = 20,
    String? afterCreatedAt,
    String? afterId,
  }) => _repo.listRequests(
    status: status,
    limit: limit,
    afterCreatedAt: afterCreatedAt,
    afterId: afterId,
  );

  Future<ApiResult<List<AdminLegalProposal>>> listProposals(String requestId) =>
      _repo.listProposals(requestId);

  Future<ApiResult<void>> acceptRequest(String requestId) =>
      _repo.acceptRequest(requestId);

  Future<ApiResult<void>> completeRequest(String requestId) =>
      _repo.completeRequest(requestId);
}
