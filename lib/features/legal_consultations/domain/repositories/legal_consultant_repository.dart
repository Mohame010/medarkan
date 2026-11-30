import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_consultant_entities.dart';

abstract interface class LegalConsultantRepository {
  Future<ApiResult<ConsultantEntitlements>> entitlements();
  Future<ApiResult<List<LegalRequestSummary>>> listRequests({
    required LegalRequestFilters filters,
    String? afterPublishedAt,
    String? afterId,
    int limit = 20,
  });
  Future<ApiResult<LegalRequestSummary>> getRequest(String requestId);
  Future<ApiResult<String>> submitProposal({
    required String requestId,
    required String message,
    required bool consent,
    String? contactPhone,
  });
  Future<ApiResult<void>> withdrawProposal(String proposalId);
  Future<ApiResult<void>> declineDirect(String requestId);
  Future<ApiResult<List<LegalProposal>>> myProposals({
    String? afterCreatedAt,
    String? afterId,
    int limit = 20,
  });
  Future<ApiResult<LegalMatch>> getMatch(String requestId);
  Future<ApiResult<List<ConsultantReview>>> reviews({
    String? afterCreatedAt,
    String? afterRequestId,
    int limit = 20,
  });
  Future<ApiResult<ConsultantOwnProfile>> getProfile();
  Future<ApiResult<void>> updateProfile({
    required List<String> specialties,
    required String bio,
    required int hourlyRatePiasters,
  });
  Future<ApiResult<List<ConsultantPlan>>> plans();
}
