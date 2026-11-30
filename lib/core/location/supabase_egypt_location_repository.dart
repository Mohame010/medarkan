import 'dart:io';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/location/egypt_admin_location.dart';
import 'package:medarkan/core/location/egypt_location_repository.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseEgyptLocationRepository implements EgyptLocationRepository {
  SupabaseEgyptLocationRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  final Map<int, List<EgyptCenter>> _cache = {};

  @override
  Future<ApiResult<List<EgyptCenter>>> getCentersForGovernorates(
    Iterable<int> governorateIds,
  ) async {
    final ids = governorateIds.toSet().toList(growable: false)..sort();
    final missing = ids.where((id) => !_cache.containsKey(id)).toList();
    if (missing.isNotEmpty) {
      try {
        final rows =
            await _client
                    .from('egypt_centers')
                    .select(
                      'code,governorate_id,name_ar,name_en,'
                      'egypt_areas(code,name_ar,name_en)',
                    )
                    .inFilter('governorate_id', missing)
                    .eq('is_active', true)
                    .order('sort_order')
                as List<dynamic>;
        for (final id in missing) {
          _cache[id] = <EgyptCenter>[];
        }
        for (final value in rows) {
          final row = value as Map<String, dynamic>;
          final center = EgyptCenter(
            code: row['code'] as String,
            governorateId: (row['governorate_id'] as num).toInt(),
            nameAr: row['name_ar'] as String,
            nameEn: row['name_en'] as String,
            areas: ((row['egypt_areas'] as List<dynamic>?) ?? const [])
                .map((value) {
                  final area = value as Map<String, dynamic>;
                  return EgyptArea(
                    code: area['code'] as String,
                    nameAr: area['name_ar'] as String,
                    nameEn: area['name_en'] as String,
                  );
                })
                .toList(growable: false),
          );
          _cache[center.governorateId]!.add(center);
        }
      } on SocketException {
        return const ApiResult.failure(NetworkFailure(code: 'offline'));
      } on PostgrestException catch (error) {
        return ApiResult.failure(
          ServerFailure(message: error.message, code: error.code),
        );
      } catch (error) {
        AppLogger.error('Egypt locations load failed', error: error);
        return const ApiResult.failure(UnknownFailure(code: 'unknown'));
      }
    }

    return ApiResult.success([for (final id in ids) ...?_cache[id]]);
  }
}
