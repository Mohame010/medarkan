import 'dart:io';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/verification/verification_upload_path.dart';
import 'package:medarkan/features/urgent/data/urgent_models.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/domain/repositories/urgent_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const urgentPageSize = 20;

class UrgentRepositoryImpl implements UrgentRepository {
  UrgentRepositoryImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<ApiResult<int>> countLive() async => _call(() async {
    final value = await _client.rpc<num>('count_live_urgent_requests');
    return value.toInt();
  });

  @override
  Future<ApiResult<UrgentPage>> listLive({UrgentCursor? after}) =>
      _list('list_urgent_requests', after: after);

  @override
  Future<ApiResult<UrgentPage>> listMine({UrgentCursor? after}) =>
      _list('my_urgent_requests', after: after);

  Future<ApiResult<UrgentPage>> _list(
    String rpc, {
    UrgentCursor? after,
  }) async => _call(() async {
    if (after != null &&
        (!isUuid(after.id) || DateTime.tryParse(after.createdAtRaw) == null)) {
      throw const FormatException('invalid_filter');
    }
    final rows = await _client.rpc<List<dynamic>>(
      rpc,
      params: {
        'p_limit': urgentPageSize + 1,
        'p_after_created_at': after?.createdAtRaw,
        'p_after_id': after?.id,
      },
    );
    final parsed = rows
        .map((row) => UrgentModels.request(row as Map<String, dynamic>))
        .toList();
    final hasMore = parsed.length > urgentPageSize;
    final items = hasMore ? parsed.take(urgentPageSize).toList() : parsed;
    return UrgentPage(
      items,
      hasMore ? UrgentCursor(items.last.createdAtRaw, items.last.id) : null,
    );
  });

  @override
  Future<ApiResult<UrgentEntitlements>> entitlements(String pharmacyId) =>
      _single('get_my_urgent_entitlements', {
        'p_pharmacy_id': pharmacyId,
      }, UrgentModels.entitlements);

  @override
  Future<ApiResult<UrgentOverview>> overview(String pharmacyId) => _single(
    'get_urgent_service_overview',
    {'p_pharmacy_id': pharmacyId},
    UrgentModels.overview,
  );

  @override
  Future<ApiResult<UrgentCreation>> create({
    required String pharmacyId,
    required String area,
    String centerCode = '',
    String areaCode = '',
    required DateTime startsAt,
    required int durationHours,
    required int feePiasters,
    required String positionType,
    String? contactPhone,
  }) => _single('create_urgent_coverage_request', {
    'p_pharmacy_id': pharmacyId,
    'p_area': area,
    'p_center_code': centerCode,
    'p_area_code': areaCode,
    'p_starts_at': startsAt.toUtc().toIso8601String(),
    'p_duration_hours': durationHours,
    'p_fee_piasters': feePiasters,
    'p_position_type': positionType,
    'p_contact_phone': contactPhone,
  }, UrgentModels.creation);

  @override
  Future<ApiResult<String>> respond({
    required String requestId,
    required int etaMinutes,
    required bool consent,
    String? contactPhone,
  }) => _call(
    () => _client.rpc<String>(
      'respond_to_urgent_request',
      params: {
        'p_request_id': requestId,
        'p_eta_minutes': etaMinutes,
        'p_consent_share': consent,
        'p_contact_phone': contactPhone,
      },
    ),
  );

  @override
  Future<ApiResult<void>> withdraw(String responseId) =>
      _void('withdraw_urgent_response', {'p_response_id': responseId});
  @override
  Future<ApiResult<void>> cancel(String requestId) =>
      _void('cancel_urgent_request', {'p_request_id': requestId});
  @override
  Future<ApiResult<void>> choose(String responseId) =>
      _void('choose_urgent_response', {'p_response_id': responseId});

  @override
  Future<ApiResult<List<UrgentOwnerResponse>>> listResponses(
    String requestId,
  ) => _call(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'owner_list_urgent_responses',
      params: {'p_request_id': requestId, 'p_limit': 50},
    );
    return rows
        .map((row) => UrgentModels.response(row as Map<String, dynamic>))
        .toList(growable: false);
  });

  @override
  Future<ApiResult<List<UrgentPaymentItem>>> listPayments(String status) =>
      _call(() async {
        final rows = await _client.rpc<List<dynamic>>(
          'admin_list_urgent_payments',
          params: {'p_status': status, 'p_limit': 50},
        );
        return rows
            .map((row) => UrgentModels.payment(row as Map<String, dynamic>))
            .toList(growable: false);
      });

  @override
  Future<ApiResult<void>> confirmPayment(String requestId) =>
      _void('admin_confirm_urgent_payment', {'p_request_id': requestId});
  @override
  Future<ApiResult<void>> markRefunded(String requestId) =>
      _void('admin_mark_urgent_refunded', {'p_request_id': requestId});

  @override
  Future<ApiResult<List<UrgentMyResponse>>> listMyResponses() =>
      _call(() async {
        final rows = await _client.rpc<List<dynamic>>(
          'my_urgent_responses',
          params: {'p_limit': 50},
        );
        return rows
            .map((row) => UrgentModels.myResponse(row as Map<String, dynamic>))
            .toList(growable: false);
      });

  @override
  Future<ApiResult<String>> ownerResponseContact(String responseId) => _call(
    () => _client.rpc<String>(
      'owner_get_urgent_response_contact',
      params: {'p_response_id': responseId},
    ),
  );

  @override
  Future<ApiResult<String>> myMatchContact(String requestId) => _call(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'get_my_urgent_match',
      params: {'p_request_id': requestId},
    );
    if (rows.isEmpty) throw const FormatException('match_not_found');
    return (rows.first as Map<String, dynamic>)['owner_contact_phone']
        as String;
  });

  @override
  Future<ApiResult<void>> markOutcome(String requestId, String outcome) =>
      _void('owner_mark_outcome', {
        'p_request_id': requestId,
        'p_outcome': outcome,
      });

  @override
  Future<ApiResult<FawaterakInvoice>> createOnlineInvoice(String requestId) =>
      _call(() async {
        final res = await _client.functions.invoke(
          'fawaterak-create-invoice',
          body: {'request_id': requestId},
        );
        if (res.status != 200) {
          final data = res.data;
          final error = data is Map ? data['error'] : null;
          throw ServerFailure(
            message: 'Failed to create Fawaterak invoice',
            code: error?.toString() ?? 'invoice_creation_failed',
          );
        }
        final data = res.data as Map<String, dynamic>;
        return UrgentModels.fawaterakInvoice(data);
      });

  @override
  Future<ApiResult<UrgentPaymentStatus>> checkPaymentStatus(String requestId) =>
      _call(() async {
        final rows = await _client.rpc<List<dynamic>>(
          'get_urgent_payment_status',
          params: {'p_request_id': requestId},
        );
        if (rows.isEmpty) throw const FormatException('invalid_response');
        final current = UrgentModels.paymentStatus(
          rows.first as Map<String, dynamic>,
        );
        if (current.isPaid) {
          AppLogger.info(
            '[FawaterakPayment] already confirmed in database '
            'requestId=$requestId status=${current.status} '
            'paymentStatus=${current.paymentStatus}',
          );
          return current;
        }

        try {
          AppLogger.info(
            '[FawaterakPayment] checking provider status '
            'requestId=$requestId invoiceId=${current.fawaterakInvoiceId}',
          );
          final res = await _client.functions.invoke(
            'fawaterak-check-status',
            body: {'request_id': requestId},
          );
          if (res.status == 200 && res.data is Map) {
            final data = res.data as Map<String, dynamic>;
            AppLogger.info(
              '[FawaterakPayment] provider status received '
              'requestId=$requestId traceId=${data['trace_id']} '
              'isPaid=${data['is_paid']} providerPaid=${data['provider_paid']} '
              'invoiceStatus=${data['provider_invoice_status']} '
              'requestStatus=${data['status']} reason=${data['reason']}',
            );
            if (data['is_paid'] == true) {
              final updatedRows = await _client.rpc<List<dynamic>>(
                'get_urgent_payment_status',
                params: {'p_request_id': requestId},
              );
              if (updatedRows.isNotEmpty) {
                return UrgentModels.paymentStatus(
                  updatedRows.first as Map<String, dynamic>,
                );
              }
            }
          }
        } catch (error, stackTrace) {
          AppLogger.warning(
            '[FawaterakPayment] status check failed requestId=$requestId '
            'invoiceId=${current.fawaterakInvoiceId}',
            error: error,
            stackTrace: stackTrace,
          );
        }
        return current;
      });

  Future<ApiResult<T>> _single<T>(
    String rpc,
    Map<String, Object?> params,
    T Function(Map<String, dynamic>) parser,
  ) => _call(() async {
    final rows = await _client.rpc<List<dynamic>>(rpc, params: params);
    if (rows.isEmpty) throw const FormatException('invalid_response');
    return parser(rows.first as Map<String, dynamic>);
  });

  Future<ApiResult<void>> _void(String rpc, Map<String, Object?> params) =>
      _call(() async {
        await _client.rpc<void>(rpc, params: params);
      });

  Future<ApiResult<T>> _call<T>(Future<T> Function() action) async {
    try {
      return ApiResult.success(await action());
    } on Failure catch (failure) {
      AppLogger.warning(
        'Urgent service failure: code=${failure.code} message=${failure.message}',
        tag: 'UrgentRepository',
      );
      return ApiResult.failure(failure);
    } on SocketException catch (error, stackTrace) {
      AppLogger.warning(
        'Urgent service network error',
        tag: 'UrgentRepository',
        error: error,
        stackTrace: stackTrace,
      );
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error, stackTrace) {
      AppLogger.error(
        'Urgent RPC PostgrestException: code=${error.code} '
        'message=${error.message} details=${error.details} hint=${error.hint}',
        tag: 'UrgentRepository',
        error: error,
        stackTrace: stackTrace,
      );
      return ApiResult.failure(
        ServerFailure(
          message: error.message.isNotEmpty
              ? '${error.message}'
                    '${error.details != null ? ' (${error.details})' : ''}'
                    '${error.hint != null ? ' [hint: ${error.hint}]' : ''}'
              : 'Urgent service request failed',
          code: _code(error.message),
        ),
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'Urgent service request failed',
        tag: 'UrgentRepository',
        error: error,
        stackTrace: stackTrace,
      );
      return ApiResult.failure(
        UnknownFailure(code: 'unknown', message: error.toString()),
      );
    }
  }

  static String _code(String message) =>
      _known.contains(message) ? message : 'unknown';

  static const _known = {
    'unauthorized',
    'profile_missing',
    'wrong_role',
    'pharmacy_not_found',
    'pharmacy_not_verified',
    'pharmacy_location_required',
    'pharmacy_suspended',
    'invalid_area',
    'invalid_location_details',
    'invalid_start_time',
    'invalid_duration',
    'invalid_position_type',
    'invalid_fee',
    'active_request_exists',
    'too_many_requests_today',
    'contact_phone_required',
    'invalid_phone',
    'request_not_found',
    'request_not_live',
    'request_expired',
    'invalid_state',
    'response_not_found',
    'already_responded',
    'cannot_respond_own',
    'not_verified',
    'credential_expired',
    'consent_required',
    'invalid_eta',
    'too_many_responses_today',
    'invalid_outcome',
    'invalid_filter',
    'forbidden',
  };
}
