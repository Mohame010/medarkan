import 'dart:typed_data';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/verification/verification_upload_path.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_owner_entities.dart';
import 'package:medarkan/features/legal_consultations/domain/repositories/legal_owner_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LegalOwnerRepositoryImpl implements LegalOwnerRepository {
  LegalOwnerRepositoryImpl({required SupabaseClient client}) : _client = client;
  final SupabaseClient _client;
  static const _bucket = 'pharmacist-verification';

  @override
  Future<ApiResult<LegalOwnerEntitlements>> entitlements() => _one(
    'get_my_legal_entitlements',
    const {},
    (r) => LegalOwnerEntitlements(
      canCreate: r['can_create'] as bool,
      dailyRemaining: (r['requests_remaining_today'] as num).toInt(),
      openRemaining: (r['open_requests_remaining'] as num).toInt(),
      directRemaining: (r['direct_remaining_today'] as num).toInt(),
      phoneRequired: r['contact_phone_required'] as bool,
    ),
  );

  @override
  Future<ApiResult<List<LegalOwnerRequest>>> myRequests({
    LegalOwnerFilters filters = const LegalOwnerFilters(),
    String? afterCreatedAt,
    String? afterId,
    int limit = 20,
  }) => _list('my_legal_requests', {
    'p_status': filters.status,
    'p_limit': limit,
    'p_after_created_at': afterCreatedAt,
    'p_after_id': afterId,
  }, _request);

  @override
  Future<ApiResult<LegalOwnerRequest>> request(String id) async {
    final result = await myRequests(limit: 100);
    if (result.isFailure) return ApiResult.failure(result.failureOrNull!);
    for (final item in result.dataOrNull!) {
      if (item.id == id) return ApiResult.success(item);
    }
    return const ApiResult.failure(
      ServerFailure(code: 'request_not_found', message: 'request_not_found'),
    );
  }

  @override
  Future<ApiResult<({String requestId, String uploadBatchId})>> createDraft({
    required String category,
    required String urgency,
    required String title,
    required String description,
    String? pharmacyId,
    String? consultantId,
    String? contactPhone,
  }) async {
    try {
      final rows = await _client.rpc<List<dynamic>>(
        'create_legal_request_draft',
        params: {
          'p_category': category,
          'p_urgency': urgency,
          'p_title': title,
          'p_description': description,
          'p_pharmacy_id': pharmacyId,
          'p_target_consultant_id': consultantId,
          'p_contact_phone': contactPhone,
        },
      );
      final r = rows.single as Map<String, dynamic>;
      return ApiResult.success((
        requestId: r['request_id'] as String,
        uploadBatchId: r['upload_batch_id'] as String,
      ));
    } catch (e) {
      return ApiResult.failure(_failure(e));
    }
  }

  @override
  Future<ApiResult<void>> publish(String requestId) =>
      _void('publish_legal_request', {'p_request_id': requestId});
  @override
  Future<ApiResult<void>> cancel(String requestId) =>
      _void('cancel_legal_request', {'p_request_id': requestId});
  @override
  Future<ApiResult<List<LegalOwnerProposal>>> proposals(
    String requestId, {
    String? afterCreatedAt,
    String? afterId,
    int limit = 20,
  }) => _list('owner_list_proposals', {
    'p_request_id': requestId,
    'p_limit': limit,
    'p_after_created_at': afterCreatedAt,
    'p_after_id': afterId,
  }, _proposal);
  @override
  Future<ApiResult<void>> choose(String proposalId) =>
      _void('choose_legal_proposal', {'p_proposal_id': proposalId});
  @override
  Future<ApiResult<void>> shortlist(String proposalId) =>
      _void('shortlist_legal_proposal', {'p_proposal_id': proposalId});
  @override
  Future<ApiResult<void>> complete(String requestId) =>
      _void('mark_legal_completed', {'p_request_id': requestId});
  @override
  Future<ApiResult<void>> review(String requestId, int stars, String comment) =>
      _void('submit_legal_review', {
        'p_request_id': requestId,
        'p_stars': stars,
        'p_comment': comment,
      });

  @override
  Future<ApiResult<void>> upload(
    String batchId,
    int page,
    Uint8List bytes,
  ) async {
    final ownerId = _client.auth.currentUser?.id;
    if (ownerId == null ||
        !isUuid(ownerId) ||
        !isUuid(batchId) ||
        page < 1 ||
        page > 8)
      return const ApiResult.failure(
        ServerFailure(code: 'invalid_filter', message: 'invalid_filter'),
      );
    try {
      await _client.storage
          .from(_bucket)
          .uploadBinary(
            '$ownerId/$batchId/page-$page.jpg',
            bytes,
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: false,
            ),
          );
      return const ApiResult.success(null);
    } catch (e) {
      return ApiResult.failure(_failure(e));
    }
  }

  @override
  Future<ApiResult<void>> removeUpload(String batchId, int page) async {
    final ownerId = _client.auth.currentUser?.id;
    if (ownerId == null || !isUuid(batchId) || page < 1 || page > 8) {
      return const ApiResult.failure(
        ServerFailure(code: 'invalid_filter', message: 'invalid_filter'),
      );
    }
    try {
      await _client.storage.from(_bucket).remove([
        '$ownerId/$batchId/page-$page.jpg',
      ]);
      return const ApiResult.success(null);
    } catch (e) {
      return ApiResult.failure(_failure(e));
    }
  }

  @override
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
  }) => _list('list_consultants', {
    'p_specialty': specialty,
    'p_governorate_id': governorateId,
    'p_min_rating': minRating,
    'p_max_rate_piasters': maxRatePiasters,
    'p_sort': sort,
    'p_limit': limit,
    'p_after_rating': afterRating,
    'p_after_created_at': afterCreatedAt,
    'p_after_rate_piasters': afterRatePiasters,
    'p_after_id': afterId,
  }, _consultant);
  @override
  Future<ApiResult<LegalDirectoryConsultant>> consultant(String id) => _one(
    'get_consultant_public_profile',
    {'p_consultant_id': id},
    _consultant,
  );
  @override
  Future<ApiResult<List<LegalDirectoryReview>>> consultantReviews(
    String id, {
    String? afterCreatedAt,
    String? afterRequestId,
    int limit = 20,
  }) => _list('list_consultant_reviews', {
    'p_consultant_id': id,
    'p_limit': limit,
    'p_after_created_at': afterCreatedAt,
    'p_after_request_id': afterRequestId,
  }, _review);

  Future<ApiResult<void>> _void(
    String name,
    Map<String, Object?> params,
  ) async {
    try {
      await _client.rpc<void>(name, params: params);
      return const ApiResult.success(null);
    } catch (e) {
      return ApiResult.failure(_failure(e));
    }
  }

  Future<ApiResult<T>> _one<T>(
    String name,
    Map<String, Object?> params,
    T Function(Map<String, dynamic>) map,
  ) async {
    final r = await _list(name, params, map);
    if (r.isFailure) return ApiResult.failure(r.failureOrNull!);
    if (r.dataOrNull!.isEmpty)
      return const ApiResult.failure(
        ServerFailure(code: 'request_not_found', message: 'request_not_found'),
      );
    return ApiResult.success(r.dataOrNull!.first);
  }

  Future<ApiResult<List<T>>> _list<T>(
    String name,
    Map<String, Object?> params,
    T Function(Map<String, dynamic>) map,
  ) async {
    try {
      final rows = await _client.rpc<List<dynamic>>(name, params: params);
      return ApiResult.success(
        rows.map((e) => map(e as Map<String, dynamic>)).toList(growable: false),
      );
    } catch (e) {
      return ApiResult.failure(_failure(e));
    }
  }

  static LegalOwnerRequest _request(Map<String, dynamic> r) =>
      LegalOwnerRequest(
        id: (r['request_id'] ?? r['id']) as String,
        category: r['category'] as String,
        urgency: r['urgency'] as String,
        title: r['title'] as String,
        description: r['description'] as String? ?? '',
        governorateId: (r['governorate_id'] as num).toInt(),
        status: r['status'] as String,
        attachmentCount: (r['attachment_count'] as num?)?.toInt() ?? 0,
        publishedAtRaw:
            r['published_at'] as String? ?? r['created_at'] as String,
        expiresAt: _date(r['expires_at']),
        createdAtRaw: r['created_at'] as String,
        pharmacyId: r['pharmacy_id'] as String?,
        targetConsultantId: r['target_consultant_id'] as String?,
        completedAt: _date(r['completed_at']),
      );
  static LegalOwnerProposal _proposal(Map<String, dynamic> r) =>
      LegalOwnerProposal(
        id: r['proposal_id'] as String,
        status: r['status'] as String,
        message: r['message'] as String,
        fullName: r['full_name'] as String,
        years: (r['years_since_first_registration'] as num).toInt(),
        ratingAvg: (r['rating_avg'] as num).toDouble(),
        ratingCount: (r['rating_count'] as num).toInt(),
        isNew: r['is_new'] as bool,
        ratePiasters: (r['rate_snapshot_piasters'] as num).toInt(),
        specialties: ((r['specialties'] as List?) ?? const [])
            .map((e) => e.toString())
            .toList(growable: false),
        createdAtRaw: r['created_at'] as String,
      );
  static LegalDirectoryConsultant _consultant(Map<String, dynamic> r) =>
      LegalDirectoryConsultant(
        id: r['consultant_id'] as String,
        fullName: r['full_name'] as String,
        governorateNameAr: r['governorate_name_ar'] as String,
        governorateNameEn: r['governorate_name_en'] as String,
        bio: r['bio'] as String,
        ratePiasters: (r['hourly_rate_piasters'] as num).toInt(),
        years: (r['years_since_first_registration'] as num).toInt(),
        ratingAvg: (r['rating_avg'] as num).toDouble(),
        ratingCount: (r['rating_count'] as num).toInt(),
        isNew: r['is_new'] as bool,
        specialties: ((r['specialties'] as List?) ?? const [])
            .map((e) => e.toString())
            .toList(growable: false),
      );
  static LegalDirectoryReview _review(Map<String, dynamic> r) =>
      LegalDirectoryReview(
        requestId: r['request_id'] as String,
        stars: (r['stars'] as num).toInt(),
        comment: r['comment'] as String,
        reviewerFirstName: r['reviewer_first_name'] as String,
        governorateNameAr: r['governorate_name_ar'] as String,
        governorateNameEn: r['governorate_name_en'] as String,
        createdAtRaw: r['created_at'] as String,
      );
  static DateTime? _date(Object? v) =>
      v is String ? DateTime.tryParse(v) : null;
  static Failure _failure(Object e) {
    final msg = e is PostgrestException ? e.message : '';
    const codes = {
      'unauthorized',
      'forbidden',
      'profile_missing',
      'wrong_role',
      'not_verified',
      'no_verified_pharmacy',
      'pharmacy_required',
      'pharmacy_not_found',
      'unknown_reference',
      'invalid_category',
      'invalid_urgency',
      'invalid_title',
      'invalid_description',
      'contact_info_not_allowed',
      'contact_phone_required',
      'invalid_phone',
      'too_many_requests_today',
      'too_many_open_requests',
      'too_many_direct_inquiries',
      'request_not_found',
      'request_not_open',
      'request_expired',
      'invalid_state',
      'missing_files',
      'invalid_proposal',
      'proposal_limit_reached',
      'proposal_not_found',
      'invalid_stars',
      'invalid_comment',
      'already_reviewed',
      'review_not_allowed',
      'invalid_filter',
    };
    final code = codes.contains(msg) ? msg : 'unknown';
    return ServerFailure(code: code, message: code);
  }
}
