import 'dart:io';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/features/plans/data/models/plan_models.dart';
import 'package:medarkan/features/plans/domain/entities/plan_entities.dart';
import 'package:medarkan/features/plans/domain/repositories/plan_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PlanRepositoryImpl implements PlanRepository {
  const PlanRepositoryImpl({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  @override
  Future<ApiResult<PlanOverview>> getOverview() => _call(() async {
    final results = await Future.wait([
      _client.rpc<List<dynamic>>('list_my_available_plans'),
      _client.rpc<List<dynamic>>(
        'list_my_active_subscriptions',
        params: {'p_limit': 20},
      ),
    ]);
    return PlanOverview(
      available: results[0]
          .map((row) => PlanModels.option(row as Map<String, dynamic>))
          .toList(growable: false),
      active: results[1]
          .map((row) => PlanModels.subscription(row as Map<String, dynamic>))
          .toList(growable: false),
    );
  });

  @override
  Future<ApiResult<PlanPaymentInvoice>> createPayment(String planCode) =>
      _call(() async {
        if (!RegExp(r'^[a-z0-9_]{3,64}$').hasMatch(planCode)) {
          throw const ValidationFailure(
            message: 'Invalid plan code',
            code: 'invalid_plan_code',
          );
        }
        final response = await _client.functions.invoke(
          'fawaterak-create-plan-invoice',
          body: {'plan_code': planCode},
        );
        if (response.status != 200 || response.data is! Map) {
          final data = response.data;
          throw ServerFailure(
            message: 'Plan invoice creation failed',
            code: data is Map ? data['error']?.toString() : 'payment_failed',
          );
        }
        return PlanModels.invoice(
          Map<String, dynamic>.from(response.data as Map),
        );
      });

  @override
  Future<ApiResult<bool>> isPaymentConfirmed(String orderId) => _call(() async {
    final response = await _client.functions.invoke(
      'fawaterak-check-plan-payment',
      body: {'order_id': orderId},
    );
    if (response.status != 200 || response.data is! Map) return false;
    return (response.data as Map)['is_paid'] == true;
  });

  Future<ApiResult<T>> _call<T>(Future<T> Function() action) async {
    try {
      return ApiResult.success(await action());
    } on Failure catch (failure) {
      return ApiResult.failure(failure);
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(
        ServerFailure(message: 'Plan request failed', code: error.message),
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'Plan request failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }
}
