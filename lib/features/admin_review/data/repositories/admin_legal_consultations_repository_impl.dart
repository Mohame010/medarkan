import 'dart:io';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/features/admin_review/data/admin_review_failure_mapper.dart';
import 'package:medarkan/features/admin_review/data/models/admin_legal_consultation_model.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_legal_consultation.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_legal_consultations_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminLegalConsultationsRepositoryImpl
    implements AdminLegalConsultationsRepository {
  AdminLegalConsultationsRepositoryImpl({required SupabaseClient client})
    : _client = client;

  final SupabaseClient _client;

  @override
  Future<ApiResult<List<AdminLegalConsultation>>> listRequests({
    String? status,
    int limit = 20,
    String? afterCreatedAt,
    String? afterId,
  }) async {
    try {
      final data =
          await _client.rpc(
                'admin_list_legal_requests',
                params: {
                  'p_status': status,
                  'p_limit': limit,
                  'p_after_created_at': afterCreatedAt,
                  'p_after_id': afterId,
                },
              )
              as List<dynamic>;
      return ApiResult.success(
        data
            .map(
              (row) => AdminLegalConsultationModel.fromMap(
                row as Map<String, dynamic>,
              ),
            )
            .toList(growable: false),
      );
    } on PostgrestException catch (error) {
      return ApiResult.failure(mapAdminPostgrestFailure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'network'));
    } catch (_) {
      AppLogger.error('Admin legal requests load failed', tag: 'AdminLegal');
      return const ApiResult.failure(ServerFailure(message: 'unknown'));
    }
  }

  @override
  Future<ApiResult<List<AdminLegalProposal>>> listProposals(
    String requestId,
  ) async {
    try {
      final data =
          await _client.rpc(
                'admin_list_legal_proposals',
                params: {'p_request_id': requestId},
              )
              as List<dynamic>;
      return ApiResult.success(
        data
            .map(
              (row) => AdminLegalConsultationModel.proposalFromMap(
                row as Map<String, dynamic>,
              ),
            )
            .toList(growable: false),
      );
    } on PostgrestException catch (error) {
      return ApiResult.failure(mapAdminPostgrestFailure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'network'));
    } catch (_) {
      AppLogger.error('Admin legal proposals load failed', tag: 'AdminLegal');
      return const ApiResult.failure(ServerFailure(message: 'unknown'));
    }
  }

  @override
  Future<ApiResult<void>> acceptRequest(String requestId) => _voidRpc(
    'admin_accept_legal_request',
    {'p_request_id': requestId},
  );

  @override
  Future<ApiResult<void>> completeRequest(String requestId) => _voidRpc(
    'admin_complete_legal_request',
    {'p_request_id': requestId},
  );

  Future<ApiResult<void>> _voidRpc(
    String name,
    Map<String, dynamic> params,
  ) async {
    try {
      await _client.rpc(name, params: params);
      return const ApiResult.success(null);
    } on PostgrestException catch (error) {
      return ApiResult.failure(mapAdminPostgrestFailure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'network'));
    } catch (_) {
      AppLogger.error('Admin legal RPC failed: $name', tag: 'AdminLegal');
      return const ApiResult.failure(ServerFailure(message: 'unknown'));
    }
  }
}
