import 'dart:typed_data';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_owner_entities.dart';

abstract interface class LegalOwnerRepository {
  Future<ApiResult<LegalOwnerEntitlements>> entitlements();
  Future<ApiResult<List<LegalOwnerRequest>>> myRequests({
    LegalOwnerFilters filters = const LegalOwnerFilters(),
    String? afterCreatedAt,
    String? afterId,
    int limit = 20,
  });
  Future<ApiResult<LegalOwnerRequest>> request(String id);
  Future<ApiResult<({String requestId, String uploadBatchId})>> createDraft({
    required String category,
    required String urgency,
    required String title,
    required String description,
    String? pharmacyId,
    String? consultantId,
    String? contactPhone,
  });
  Future<ApiResult<void>> publish(String requestId);
  Future<ApiResult<void>> cancel(String requestId);
  Future<ApiResult<List<LegalOwnerProposal>>> proposals(
    String requestId, {
    String? afterCreatedAt,
    String? afterId,
    int limit = 20,
  });
  Future<ApiResult<void>> choose(String proposalId);
  Future<ApiResult<void>> shortlist(String proposalId);
  Future<ApiResult<void>> complete(String requestId);
  Future<ApiResult<void>> review(String requestId, int stars, String comment);
  Future<ApiResult<void>> upload(String batchId, int page, Uint8List bytes);
  Future<ApiResult<void>> removeUpload(String batchId, int page);
  Future<ApiResult<List<LegalDirectoryConsultant>>> consultants({
    String? specialty,
    int? governorateId,
    double? minRating,
    int? maxRatePiasters,
    String sort = 'rating',
    String? afterRating,
    String? afterCreatedAt,
    int? afterRatePiasters,
    String? afterId,
    int limit = 20,
  });
  Future<ApiResult<LegalDirectoryConsultant>> consultant(String id);
  Future<ApiResult<List<LegalDirectoryReview>>> consultantReviews(
    String id, {
    String? afterCreatedAt,
    String? afterRequestId,
    int limit = 20,
  });
}
