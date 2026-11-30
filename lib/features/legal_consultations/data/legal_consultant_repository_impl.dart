import 'dart:io';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_consultant_entities.dart';
import 'package:medarkan/features/legal_consultations/domain/repositories/legal_consultant_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LegalConsultantRepositoryImpl implements LegalConsultantRepository {
  LegalConsultantRepositoryImpl({required SupabaseClient client})
    : _client = client;
  final SupabaseClient _client;

  @override
  Future<ApiResult<ConsultantEntitlements>> entitlements() async => _rpcOne(
    'get_my_consultant_entitlements',
    const {},
    (row) => ConsultantEntitlements(
      canPropose: row['can_propose'] as bool,
      verificationState: row['verification_state'] as String,
      freeLimit: (row['free_limit'] as num).toInt(),
      freeRemaining: (row['free_remaining'] as num).toInt(),
      freeResetsAt: _date(row['free_resets_at']),
      subscriptionRemaining: (row['subscription_remaining'] as num).toInt(),
    ),
  );

  @override
  Future<ApiResult<List<LegalRequestSummary>>> listRequests({
    required LegalRequestFilters filters,
    String? afterPublishedAt,
    String? afterId,
    int limit = 20,
  }) => _rpcList('list_legal_requests', {
    'p_category': filters.category,
    'p_governorate_id': filters.governorateId,
    'p_urgency': filters.urgency,
    'p_limit': limit,
    'p_after_published_at': afterPublishedAt,
    'p_after_id': afterId,
    'p_query': filters.query,
  }, _request);

  @override
  Future<ApiResult<LegalRequestSummary>> getRequest(String requestId) =>
      _rpcOne('get_legal_request', {'p_request_id': requestId}, _request);

  @override
  Future<ApiResult<String>> submitProposal({
    required String requestId,
    required String message,
    required bool consent,
    String? contactPhone,
  }) async {
    try {
      final value = await _client.rpc<String>(
        'submit_legal_proposal',
        params: {
          'p_request_id': requestId,
          'p_message': message,
          'p_consent_share': consent,
          'p_contact_phone': contactPhone,
        },
      );
      return ApiResult.success(value);
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure());
    } catch (_) {
      return const ApiResult.failure(UnknownFailure());
    }
  }

  @override
  Future<ApiResult<void>> withdrawProposal(String proposalId) =>
      _voidRpc('withdraw_legal_proposal', {'p_proposal_id': proposalId});

  @override
  Future<ApiResult<void>> declineDirect(String requestId) =>
      _voidRpc('decline_direct_request', {'p_request_id': requestId});

  @override
  Future<ApiResult<List<LegalProposal>>> myProposals({
    String? afterCreatedAt,
    String? afterId,
    int limit = 20,
  }) => _rpcList(
    'my_legal_proposals',
    {
      'p_limit': limit,
      'p_after_created_at': afterCreatedAt,
      'p_after_id': afterId,
    },
    (row) => LegalProposal(
      id: row['proposal_id'] as String,
      requestId: row['request_id'] as String,
      requestTitle: row['request_title'] as String,
      status: row['status'] as String,
      message: row['message'] as String,
      quotaSource: row['quota_source'] as String,
      ratePiasters: (row['rate_snapshot_piasters'] as num).toInt(),
      createdAtRaw: row['created_at'] as String,
    ),
  );

  @override
  Future<ApiResult<LegalMatch>> getMatch(String requestId) => _rpcOne(
    'get_my_legal_match',
    {'p_request_id': requestId},
    (row) => LegalMatch(
      requestId: row['request_id'] as String,
      category: row['category'] as String,
      urgency: row['urgency'] as String,
      title: row['title'] as String,
      description: row['description'] as String,
      governorateId: (row['governorate_id'] as num).toInt(),
      attachmentCount: (row['attachment_count'] as num).toInt(),
      status: row['status'] as String,
      pharmacyName: row['pharmacy_name'] as String?,
      counterpartPhone: row['counterpart_phone'] as String,
    ),
  );

  @override
  Future<ApiResult<List<ConsultantReview>>> reviews({
    String? afterCreatedAt,
    String? afterRequestId,
    int limit = 20,
  }) => _rpcList(
    'my_received_reviews',
    {
      'p_limit': limit,
      'p_after_created_at': afterCreatedAt,
      'p_after_request_id': afterRequestId,
    },
    (row) => ConsultantReview(
      requestId: row['request_id'] as String,
      stars: (row['stars'] as num).toInt(),
      comment: row['comment'] as String,
      status: row['status'] as String,
      reviewerFirstName: row['reviewer_first_name'] as String,
      governorateNameAr: row['governorate_name_ar'] as String,
      governorateNameEn: row['governorate_name_en'] as String,
      createdAtRaw: row['created_at'] as String,
    ),
  );

  @override
  Future<ApiResult<ConsultantOwnProfile>> getProfile() async {
    try {
      final profile = await _client
          .from('profiles')
          .select('full_name')
          .single();
      final consultant = await _client
          .from('consultant_profiles')
          .select(
            'bar_registration_number,bar_branch_id,bar_grade,'
            'bar_first_registration_year,bio,hourly_rate_piasters,'
            'rating_avg,rating_count',
          )
          .single();
      final specialtyRows = await _client
          .from('consultant_specialties')
          .select('specialty_code');
      return ApiResult.success(
        ConsultantOwnProfile(
          fullName: profile['full_name'] as String,
          barNumber: consultant['bar_registration_number'] as String,
          barBranchId: (consultant['bar_branch_id'] as num).toInt(),
          barGrade: consultant['bar_grade'] as String,
          firstRegistrationYear:
              (consultant['bar_first_registration_year'] as num).toInt(),
          bio: consultant['bio'] as String,
          hourlyRatePiasters: (consultant['hourly_rate_piasters'] as num)
              .toInt(),
          ratingAverage: (consultant['rating_avg'] as num).toDouble(),
          ratingCount: (consultant['rating_count'] as num).toInt(),
          specialties: (specialtyRows as List<dynamic>)
              .map(
                (row) =>
                    (row as Map<String, dynamic>)['specialty_code'] as String,
              )
              .toList(growable: false),
        ),
      );
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure());
    } catch (_) {
      return const ApiResult.failure(UnknownFailure());
    }
  }

  @override
  Future<ApiResult<void>> updateProfile({
    required List<String> specialties,
    required String bio,
    required int hourlyRatePiasters,
  }) => _voidRpc('update_my_consultant_profile', {
    'p_specialties': specialties,
    'p_bio': bio,
    'p_hourly_rate_piasters': hourlyRatePiasters,
  });

  @override
  Future<ApiResult<List<ConsultantPlan>>> plans() async {
    try {
      final rows = await _client
          .from('plans')
          .select('code,name_ar,name_en,proposals_included,duration_days')
          .eq('audience', 'consultant')
          .eq('is_active', true)
          .order('proposals_included');
      return ApiResult.success(
        (rows as List<dynamic>)
            .map((value) {
              final row = value as Map<String, dynamic>;
              return ConsultantPlan(
                code: row['code'] as String,
                nameAr: row['name_ar'] as String,
                nameEn: row['name_en'] as String,
                proposals: (row['proposals_included'] as num).toInt(),
                durationDays: (row['duration_days'] as num).toInt(),
              );
            })
            .toList(growable: false),
      );
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure());
    } catch (_) {
      return const ApiResult.failure(UnknownFailure());
    }
  }

  Future<ApiResult<void>> _voidRpc(
    String name,
    Map<String, Object?> params,
  ) async {
    try {
      await _client.rpc<void>(name, params: params);
      return const ApiResult.success(null);
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure());
    } catch (_) {
      return const ApiResult.failure(UnknownFailure());
    }
  }

  Future<ApiResult<T>> _rpcOne<T>(
    String name,
    Map<String, Object?> params,
    T Function(Map<String, dynamic>) mapper,
  ) async {
    final result = await _rpcList(name, params, mapper);
    if (result.isFailure) return ApiResult.failure(result.failureOrNull!);
    final rows = result.dataOrNull!;
    if (rows.length != 1) {
      return const ApiResult.failure(UnknownFailure());
    }
    return ApiResult.success(rows.single);
  }

  Future<ApiResult<List<T>>> _rpcList<T>(
    String name,
    Map<String, Object?> params,
    T Function(Map<String, dynamic>) mapper,
  ) async {
    try {
      final response = await _client.rpc(name, params: params) as List<dynamic>;
      return ApiResult.success(
        response
            .map((row) => mapper(row as Map<String, dynamic>))
            .toList(growable: false),
      );
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure());
    } catch (_) {
      return const ApiResult.failure(UnknownFailure());
    }
  }

  static LegalRequestSummary _request(Map<String, dynamic> row) =>
      LegalRequestSummary(
        id: row['request_id'] as String,
        category: row['category'] as String,
        urgency: row['urgency'] as String,
        governorateId: (row['governorate_id'] as num).toInt(),
        title: row['title'] as String,
        description: row['description'] as String?,
        attachmentCount: (row['attachment_count'] as num?)?.toInt(),
        isDirect: row['is_direct'] as bool,
        publishedAtRaw: row['published_at'] as String,
        expiresAt: DateTime.parse(row['expires_at'] as String),
        status: row['status'] as String?,
        pharmacyName: row['pharmacy_name'] as String?,
      );

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  static Failure _failure(PostgrestException error) {
    const codes = {
      'unauthorized',
      'forbidden',
      'profile_missing',
      'wrong_role',
      'not_verified',
      'credential_expired',
      'consultant_suspended',
      'unknown_reference',
      'invalid_filter',
      'request_not_found',
      'request_not_open',
      'request_expired',
      'invalid_state',
      'invalid_proposal',
      'already_proposed',
      'cannot_propose_own',
      'proposal_limit_reached',
      'quota_exhausted',
      'consent_required',
      'proposal_not_found',
      'contact_info_not_allowed',
      'invalid_specialties',
      'invalid_bio',
      'invalid_rate',
      'contact_phone_required',
      'invalid_phone',
    };
    final code = codes.contains(error.message) ? error.message : 'unknown';
    return ServerFailure(message: code, code: code);
  }
}
