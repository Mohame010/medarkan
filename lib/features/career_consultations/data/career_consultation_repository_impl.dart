import 'dart:io';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/career_consultations/domain/entities/career_consultation.dart';
import 'package:medarkan/features/career_consultations/domain/repositories/career_consultation_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CareerConsultationRepositoryImpl implements CareerConsultationRepository {
  const CareerConsultationRepositoryImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<ApiResult<List<CareerConsultation>>> listMine() => _run(() async {
    final rows = await _client
        .from('career_consultations')
        .select(
          'id,requester_role,title,description,status,created_at,received_at,completed_at,response_message,completion_method,rating',
        )
        .order('created_at', ascending: false)
        .limit(20);
    return rows.map((row) => _map(row)).toList(growable: false);
  });

  @override
  Future<ApiResult<List<CareerConsultation>>> listAdmin() => _run(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'admin_list_career_consultations',
      params: {'p_limit': 20},
    );
    return rows
        .map((row) => _map(row as Map<String, dynamic>))
        .toList(growable: false);
  });

  @override
  Future<ApiResult<List<String>>> myRoles() => _run(() async {
    final rows = await _client.from('user_roles').select('role').inFilter(
      'role',
      ['pharmacist', 'pharmacy_owner'],
    );
    return rows.map((row) => row['role'] as String).toList(growable: false);
  });

  @override
  Future<ApiResult<String>> create(
    String role,
    String title,
    String description,
  ) => _run(
    () => _client.rpc<String>(
      'request_career_consultation',
      params: {'p_role': role, 'p_title': title, 'p_description': description},
    ),
  );

  @override
  Future<ApiResult<void>> update(
    String id,
    String status,
    String? message,
    String? completionMethod,
  ) => _run(() async {
    await _client.rpc<void>(
      'admin_update_career_consultation',
      params: {
        'p_id': id,
        'p_status': status,
        'p_message': message,
        'p_completion_method': completionMethod,
      },
    );
  });

  @override
  Future<ApiResult<void>> rate(String id, int stars, String? review) =>
      _run(() async {
        await _client.rpc<void>(
          'rate_career_consultation',
          params: {'p_id': id, 'p_rating': stars, 'p_review': review},
        );
      });

  CareerConsultation _map(Map<String, dynamic> row) => CareerConsultation(
    id: row['id'] as String,
    role: row['requester_role'] as String,
    title: row['title'] as String,
    description: row['description'] as String,
    status: row['status'] as String,
    createdAt: DateTime.parse(row['created_at'] as String),
    fullName: row['full_name'] as String?,
    phone: row['phone'] as String?,
    responseMessage: row['response_message'] as String?,
    completionMethod: row['completion_method'] as String?,
    receivedAt: DateTime.tryParse(row['received_at'] as String? ?? ''),
    completedAt: DateTime.tryParse(row['completed_at'] as String? ?? ''),
    rating: (row['rating'] as num?)?.toInt(),
  );

  Future<ApiResult<T>> _run<T>(Future<T> Function() action) async {
    try {
      return ApiResult.success(await action());
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(
        ServerFailure(
          message: 'Career consultation request failed',
          code: error.message,
        ),
      );
    } catch (_) {
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }
}
